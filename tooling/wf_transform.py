#!/usr/bin/env python3
"""RLE-aware phase-truncation transform for reMarkable Gallery-3 .eink tables.

Makes one (mode, temperature) band's drive shorter by dropping trailing phases,
then fixes every structural field so the table stays valid:
  * truncates the band's RLE stream at a clean phase boundary + re-emits the
    0xff band-end sentinel,
  * shrinks the decompressed buffer by the removed bytes,
  * decrements every L1 and L2 offset-table entry that points PAST the cut,
  * fixes the total-size header field (dec[4:8], big-endian).

The band data is a stream of 2-byte [value, count] groups (each = count+1
samples) plus 0xfc run-escapes, terminated by 0xff. getFrame accumulates
samples; phase index = (1 + samples*w11) // phases_per_page. We cut after the
last group whose phase index is < K (keep K phases), which is always a clean
group boundary, then write the 0xff sentinel.

Usage:
  python3 wf_transform.py <in.eink> <out.eink> <mode> <temp> <keep_phases>
"""
import struct
import sys
import eink_codec as c


def u24_at(dec, o):
    return struct.unpack('<I', dec[o:o+4])[0] & 0xffffff


def set_u24_at(dec, o, v):
    hi = dec[o+3]                     # preserve the slot's 4th byte
    struct.pack_into('<I', dec, o, (v & 0xffffff) | (hi << 24))


def parse_band(dec, start, ppp, bits, s1, s2):
    """Port of getFrame @0x5ba08, recording (phase_reached, byte_pos_after) per
    group. Returns (groups, sentinel_pos)."""
    x15 = start
    if dec[x15] == s1:
        return [], start
    w11 = 2 if bits == 4 else 4
    w13 = 1 if bits == 4 else 3
    w14 = (-w11) & 0xffffffff
    w12 = ppp
    w9 = 0
    groups = []
    w16 = dec[x15]
    while True:
        if s2 != (w16 & 0xff):
            w16v = dec[x15+1]; x15 += 2
            w17 = w16v + 1
            w16acc = (w11 * w16v + w9) & 0xffffffff
            w9 = (w11 * w17 + w9) & 0xffffffff
            w0 = ((w13 + w16acc) & 0xffffffff) // w12
            groups.append((w0, x15))
            w16 = dec[x15]
            if w16 == s1:
                return groups, x15
        else:
            w16b = dec[x15+1]; x15 += 2
            if w16b == s2:
                w16 = dec[x15]
                if w16 == s1:
                    return groups, x15
                continue
            while True:
                w16c = dec[x15]; x15 += 1
                w9 = (w9 + w11) & 0xffffffff
                if w16c != s2:
                    break
            w16acc = (w14 + w9) & 0xffffffff
            w0 = ((w13 + w16acc) & 0xffffffff) // w12
            groups.append((w0, x15))
            w16 = dec[x15]
            if w16 == s1:
                return groups, x15


def true_boundaries(dec, start, s1, s2):
    """Byte-accurate walk of the band, returning the set of positions that are
    genuine group boundaries (where a fresh group starts). A run is 0xfc<bytes>0xfc
    (delimited on both ends by s2); we consume it fully so the boundary after it
    is where load_wf_data also restarts. Returns (boundary_positions, sentinel)."""
    x = start
    bounds = set()
    if dec[x] == s1:
        return bounds, x
    while True:
        b = dec[x]
        if b == s1:
            return bounds, x
        if (b & 0xff) != s2:
            x += 2                          # [value, count] pair
        else:
            b1 = dec[x + 1]; x += 2
            if b1 == s2:                    # escaped literal 0xfc
                bounds.add(x)
                continue
            while dec[x] != s2:             # run body until closing 0xfc
                x += 1
            x += 1                          # consume closing 0xfc
        bounds.add(x)


def transform(filedata, mode, temp, keep_phases):
    raw, hdr = c.eink_decode(filedata)
    dec = bytearray(raw)
    d36 = dec[36]
    ppp = 1024 if (d36 & 0xc) == 4 else 256
    bits = 4 if (d36 & 0x3) == 1 else 2
    s1 = dec[40]; s2 = dec[41]
    base1 = u24_at(dec, 0x20)
    nmodes = dec[37]; ntemps = dec[38] + 1

    l1 = u24_at(dec, base1 + 4*mode)
    band_start = u24_at(dec, l1 + 4*temp)

    groups, sent_pos = parse_band(dec, band_start, ppp, bits, s1, s2)
    cur_phases = (groups[-1][0] + 1) if groups else 0
    if keep_phases >= cur_phases:
        raise SystemExit(f"keep_phases {keep_phases} >= current {cur_phases}")
    if keep_phases < 1:
        raise SystemExit("keep_phases must be >= 1")

    # parse_band tracks phase counts faithfully but its position after a run does
    # NOT always coincide with load_wf_data's group restart. Snap the cut to a
    # TRUE byte-accurate group boundary so the truncated stream re-parses cleanly.
    bounds, _ = true_boundaries(dec, band_start, s1, s2)
    cut_after = None
    for phase_reached, byte_pos in groups:
        if phase_reached < keep_phases and byte_pos in bounds:
            cut_after = byte_pos
        elif phase_reached >= keep_phases:
            break
    if cut_after is None:
        raise SystemExit("no safe group boundary found below keep_phases")

    old_end = sent_pos + 1               # one past old 0xff
    removed = old_end - (cut_after + 1)  # bytes removed
    if removed <= 0:
        raise SystemExit("internal: nothing removed")

    new_dec = bytearray(dec[:cut_after])
    new_dec.append(s1)
    new_dec += dec[old_end:]

    # Fix every L1/L2 offset that points at or past old_end (shift down). No
    # valid offset may land strictly inside (cut_after, old_end) — that region
    # was interior band bytes.
    def fix_offset(o):
        v = u24_at(new_dec, o)
        if v >= old_end:
            set_u24_at(new_dec, o, v - removed)
        elif v > cut_after:
            raise SystemExit(f"offset @{hex(o)}={hex(v)} inside removed region")

    for m in range(nmodes):
        fix_offset(base1 + 4*m)
        l1m = u24_at(new_dec, base1 + 4*m)
        for t in range(ntemps):
            fix_offset(l1m + 4*t)

    struct.pack_into('>I', new_dec, 4, len(new_dec))   # total-size field
    return bytes(new_dec), hdr, cur_phases, keep_phases, removed


def verify(new_dec, mode, temp, keep_phases):
    """Re-parse the transformed buffer and confirm the band now has keep_phases
    and all offsets are consistent."""
    dec = bytearray(new_dec)
    d36 = dec[36]
    ppp = 1024 if (d36 & 0xc) == 4 else 256
    bits = 4 if (d36 & 0x3) == 1 else 2
    s1 = dec[40]; s2 = dec[41]
    base1 = u24_at(dec, 0x20)
    l1 = u24_at(dec, base1 + 4*mode)
    band_start = u24_at(dec, l1 + 4*temp)
    groups, _ = parse_band(dec, band_start, ppp, bits, s1, s2)
    got = (groups[-1][0] + 1) if groups else 0
    assert got == keep_phases, f"post-transform band has {got} phases, expected {keep_phases}"
    # total size field must match
    assert struct.unpack('>I', dec[4:8])[0] == len(dec), "total-size mismatch"
    return got


def main():
    if len(sys.argv) != 6:
        print(__doc__); sys.exit(2)
    inf, outf = sys.argv[1], sys.argv[2]
    mode, temp, keep = int(sys.argv[3]), int(sys.argv[4]), int(sys.argv[5])
    fd = open(inf, 'rb').read()
    new_dec, hdr, cur, kept, removed = transform(fd, mode, temp, keep)
    assert len(new_dec) < 0x100000, f"decompressed {len(new_dec)} >= 1MiB"
    got = verify(new_dec, mode, temp, keep)
    out = c.eink_encode(new_dec, hdr)
    rdec, _ = c.eink_decode(out)          # round-trip through the codec
    assert bytes(rdec) == new_dec, "codec round-trip changed the buffer"
    open(outf, 'wb').write(out)
    print(f"{inf} -> {outf}: mode{mode}/T{temp} {cur}->{got} phases "
          f"(-{cur-kept}), removed {removed} B, file {len(fd)}->{len(out)} B, "
          f"decompressed {len(rdec)} B  [verified]")


if __name__ == '__main__':
    main()
