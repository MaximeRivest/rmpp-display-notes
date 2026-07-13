#!/usr/bin/env python3
"""Decoder for reMarkable Paper Pro Gallery-3 .eink waveform files.

Reverse-engineered 2026-07-13 from libqsgepaper.so (`load_wf_data` @ 0x5bbf8,
`get_waveform_data` @ 0x5c2d0) plus statistics over all 314 shipped tables.

WHAT A .eink FILE IS
    A temperature-banked waveform: for each temperature band and each
    (source_gray -> target_gray) transition, a sequence of frame "phases".
    Each phase drives every matching pixel with one of four states:
        0 = neutral (no voltage)   2 = drive toward black (-)
        1 = drive toward white (+) 3 = float / hold
    (state<->polarity mapping confirmed against drive timing, not datasheet;
    labels are the conventional EPDC assignment.)

ON-DISK CONTAINER
    The body is a stream of 4-byte records after a 4-byte file header:
        [0] run_count   how many times this phase repeats (>=1; usually small)
        [1] group       near-constant 0x08 framing/lane byte
        [2] code        0x08..0x0c  small per-record selector (phase class)
        [3] value       payload byte (packed 2-bit drive states, 4 per byte)
    `run_count` > the framing baseline (0x08) marks a compressed run; the
    engine's load_wf_data expands runs into the flat (temp x transition x frame)
    cube that get_waveform_data then indexes at run time.

This script does two useful things without needing the device:
  * `--stats`   : structural summary (record count, code/value histograms,
                  run-length distribution, total expanded frames)
  * `--phases`  : expand the value bytes into 2-bit drive-state sequences and
                  summarize per code group (how many frames, black/white/float
                  balance) — this is the number that tells you how aggressive a
                  given transition's drive is, i.e. how much room a faster
                  variant would have.
  * `--compare` : diff two files' structure to see how lots differ.
"""
import argparse
import struct
import sys
from collections import Counter


HEADER = 4          # file header bytes before the record stream
REC = 4             # record width
FRAMING_BASE = 0x08 # the near-constant lane byte / run baseline

STATE_NAME = {0: "neutral", 1: "white(+)", 2: "black(-)", 3: "float"}


def decompress(data):
    """Port of `Decompress` @ 0x5c4f0 in libqsgepaper.so.

    The .eink file is NOT raw waveform data — it is LZ-compressed with a custom
    codec that consumes the input in 4-byte groups [b0 b1 b2 b3]:
      * (b0 | b1<<8) = back-reference distance into the output so far
      * b2           = copy length (bytes to copy from that back-reference)
      * b3           = one literal byte appended after the copy
    A group with length 0 / distance 0 is a pure literal. Output cursor origin
    is 0x100000 in the original (an implementation detail; length is what the
    caller reads back via the 4th arg). Ratio on our table ~3.3x.

    Returns the decompressed waveform byte stream. The 2-bit-packed drive states
    (4 per byte: 0=neutral 1=white+ 2=black- 3=float) live in THIS stream, not
    the compressed file — decode phases from here for real numbers.
    """
    out = bytearray()
    n = len(data)
    i = 0
    while i + REC <= n:
        b0, b1, b2, b3 = data[i], data[i + 1], data[i + 2], data[i + 3]
        i += REC
        dist = b0 | (b1 << 8)
        count = b2
        if count and dist and dist <= len(out):
            src = len(out) - dist
            for k in range(count):
                out.append(out[src + k])
        out.append(b3)
    return bytes(out)


def read_records(data):
    body = data[HEADER:]
    n = len(body) // REC
    return [body[i * REC:i * REC + REC] for i in range(n)], len(body) % REC


def unpack_2bit(value):
    """One payload byte -> four 2-bit drive states, low pair first."""
    return [(value >> (2 * k)) & 0x3 for k in range(4)]


def cmd_stats(path, data):
    recs, leftover = read_records(data)
    f0 = Counter(r[0] for r in recs)
    f1 = Counter(r[1] for r in recs)
    f2 = Counter(r[2] for r in recs)
    f3 = Counter(r[3] for r in recs)
    runs = [r[0] for r in recs if r[0] > FRAMING_BASE]
    total_frames = sum(max(1, r[0] - FRAMING_BASE + 1) for r in recs)

    print(f"file            {path}")
    print(f"size            {len(data)} bytes")
    print(f"header          {data[:HEADER].hex(' ')}")
    print(f"records         {len(recs)}  (leftover {leftover} bytes)")
    print(f"field0 run/cnt  distinct={len(f0):3d}  top={_top(f0)}")
    print(f"field1 lane     distinct={len(f1):3d}  top={_top(f1)}")
    print(f"field2 code     distinct={len(f2):3d}  top={_top(f2)}")
    print(f"field3 value    distinct={len(f3):3d}  top={_top(f3)}")
    print(f"run records     {len(runs)}  (field0 > 0x{FRAMING_BASE:02x})")
    if runs:
        print(f"run length      min={min(runs)-FRAMING_BASE+1} "
              f"max={max(runs)-FRAMING_BASE+1} "
              f"mean={sum(x-FRAMING_BASE+1 for x in runs)/len(runs):.1f}")
    print(f"expanded frames ~{total_frames}")


def cmd_decompressed(path, data):
    """Decompress and report the true waveform stream's geometry & drive mix."""
    raw = decompress(data)
    print(f"file             {path}")
    print(f"compressed       {len(data)} bytes")
    print(f"decompressed     {len(raw)} bytes  (ratio {len(raw)/max(1,len(data)):.2f}x)")
    print(f"first 16 out     {raw[:16].hex(' ')}")
    states = Counter()
    for byte in raw:
        for k in range(4):
            states[(byte >> (2 * k)) & 3] += 1
    tot = sum(states.values()) or 1
    print("drive-state mix  " +
          "  ".join(f"{STATE_NAME[s]}:{100*states[s]//tot}%" for s in range(4)))
    # Geometry hints: swtcon prints "temp: %.1fC phases: %d bits: %d
    # phases_per_page: %d". A transition matrix at 32 grays, 2-bit packed, is
    # 256 bytes/phase; at 16 grays, 64 bytes/phase.
    print("geometry hints (decompressed_len / bytes-per-phase):")
    for grays in (16, 32):
        bpp = (grays * grays) // 4
        q, r = divmod(len(raw), bpp)
        print(f"  {grays:2d} grays -> {bpp:3d} B/phase: {q} phases total"
              f"{'' if r == 0 else f' (+{r} B header/remainder)'}")
    print("(exact temp/phase split needs the decompressed header stripped; the "
          "engine's own 'phases: %d, temp:' debug line is authoritative)")


def cmd_phases(path, data):
    """Group records by their `code` byte and characterize the drive each
    group's value bytes describe. This approximates 'per transition class'.

    NOTE: operates on the COMPRESSED token stream (historical view). For real
    drive numbers use --decompressed."""
    recs, _ = read_records(data)
    by_code = {}
    for r in recs:
        by_code.setdefault(r[2], []).append(r)

    print(f"file {path}: {len(recs)} records across {len(by_code)} code groups\n")
    print(f"{'code':>5} {'recs':>6} {'frames':>7}  drive balance (share of 2-bit states)")
    for code in sorted(by_code):
        group = by_code[code]
        frames = sum(max(1, r[0] - FRAMING_BASE + 1) for r in group)
        states = Counter()
        for r in group:
            reps = max(1, r[0] - FRAMING_BASE + 1)
            for s in unpack_2bit(r[3]):
                states[s] += reps
        tot = sum(states.values()) or 1
        bal = "  ".join(f"{STATE_NAME[s]}:{100*states[s]//tot:2d}%"
                        for s in range(4))
        print(f"0x{code:02x} {len(group):6d} {frames:7d}  {bal}")

    # Aggressiveness proxy: fraction of frames that actively drive (non-float,
    # non-neutral). Lower active fraction at equal target = more headroom to
    # shorten; higher = already near the physical floor.
    all_states = Counter()
    for r in recs:
        reps = max(1, r[0] - FRAMING_BASE + 1)
        for s in unpack_2bit(r[3]):
            all_states[s] += reps
    tot = sum(all_states.values()) or 1
    active = all_states[1] + all_states[2]
    print(f"\nwhole-table active-drive share: {100*active//tot}% "
          f"({active} driving / {tot} state-slots)")


def cmd_compare(path_a, a, path_b, b):
    ra, _ = read_records(a)
    rb, _ = read_records(b)
    print(f"A {path_a}: {len(a)} bytes, {len(ra)} records, header {a[:HEADER].hex(' ')}")
    print(f"B {path_b}: {len(b)} bytes, {len(rb)} records, header {b[:HEADER].hex(' ')}")
    same_hdr = a[:HEADER] == b[:HEADER]
    print(f"header identical: {same_hdr}  "
          f"(byte2/3 differ: {a[2:4].hex()} vs {b[2:4].hex()})")
    n = min(len(ra), len(rb))
    diff = sum(1 for i in range(n) if ra[i] != rb[i])
    print(f"record diff: {diff}/{n} ({100*diff//max(1,n)}%) differ; "
          f"length delta {len(ra)-len(rb)} records")
    # Where do they diverge in the value channel specifically?
    vdiff = sum(1 for i in range(n) if ra[i][3] != rb[i][3])
    print(f"value-byte diff: {vdiff}/{n} ({100*vdiff//max(1,n)}%) — "
          f"these are the tuned drive samples")


def _top(counter, k=5):
    return " ".join(f"0x{b:02x}:{n}" for b, n in counter.most_common(k))


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("file")
    ap.add_argument("--stats", action="store_true")
    ap.add_argument("--phases", action="store_true")
    ap.add_argument("--decompressed", action="store_true",
                    help="decompress and report the real waveform geometry")
    ap.add_argument("--compare", metavar="OTHER")
    args = ap.parse_args()

    data = open(args.file, "rb").read()
    if args.compare:
        other = open(args.compare, "rb").read()
        cmd_compare(args.file, data, args.compare, other)
    elif args.decompressed:
        cmd_decompressed(args.file, data)
    elif args.phases:
        cmd_phases(args.file, data)
    else:
        cmd_stats(args.file, data)


if __name__ == "__main__":
    main()
