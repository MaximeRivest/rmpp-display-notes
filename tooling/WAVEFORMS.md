# reMarkable Paper Pro Gallery-3 waveform tables (`.eink`)

> **The authoritative write-up of the whole display stack is
> [`../quill/docs/DISPLAY-STACK.md`](../quill/docs/DISPLAY-STACK.md).** This
> directory holds the 314 `.eink` files, the codec/transform tooling, and the
> analysis scripts. Start with DISPLAY-STACK.md, then use `eink_codec.py`
> (codec), `decode_report.py` (structure), and `wf_transform.py` +
> `make_candidate.py` (editing). Disassembly snapshots in `disasm/`.

The e-paper engine (`libqsgepaper.so`, class `EPFramebufferSwtcon` /
`EPFramebufferAcep2`) loads a per-panel waveform at boot:

```
Loading waveforms from: /usr/share/remarkable/GAL3_<fpl>_<id>_..._TC.eink
```

`/usr/share/remarkable/` ships **314** of them; the engine matches one to the
glass by decoding the EPD serial (panel FPL lot + TFT id) via `wf_search`.
For the device in this repo the match is
`GAL3_AAB0B6_ID2411_AC118TC1F2_AD1004-LHA_TC.eink` (fpl `AAB0B6`, tft `C0F`).

All 314 files are copied into this directory (personal copies from an owned
device). `decode_eink.py` parses them; no device needed.

## What a waveform is

For each **temperature band** and each **(source gray → target gray)
transition**, the table stores a sequence of frame *phases*. Each phase drives
every matching pixel with one of four 2-bit states:

| code | meaning |
|------|---------|
| 0 | neutral (no voltage) |
| 1 | drive toward white (+) |
| 2 | drive toward black (−) |
| 3 | float / hold |

A full panel update = play every pixel's transition sequence, frame by frame,
in lockstep. More frames = slower but cleaner; this is the knob Wenting Zhang's
Modos work trades against contrast. **The Paper Pro's scheduler already does
per-region concurrent drive** (measured), so the only remaining lever for
speed on this hardware is *this file* — shorter/gentler sequences.

## On-disk format (reverse-engineered)

**The file is LZ-compressed.** The 4-byte "records" are compression tokens, not
waveform samples — decompress first (`Decompress` @ 0x5c4f0 in libqsgepaper.so,
ported in `decode_eink.py::decompress`). Each 4-byte input group is
`[dist_lo, dist_hi, copy_len, literal]`: copy `copy_len` bytes from
`output_len − (dist_lo | dist_hi<<8)` back in the output, then append one
`literal` byte. Ratio ≈ 3.3×. The 4-byte file header `08 0c XX XX` (bytes 0–1
constant, 2–3 per-lot id) is itself the first compression group.

### Decompressed waveform cube (the real data)

Our table: 277 479 compressed → **909 631** decompressed bytes. After a
**63-byte header**, the body is **exactly 3553 phases × 256 bytes/phase**:

- **32 gray levels** → 32×32 = **1024 transitions per phase**, 2-bit packed =
  256 bytes/phase. (`bits`, `phases_per_page` from the engine's own debug line
  `temp: %.1fC, phases: %d, bits: %d, phases_per_page: %d`.)
- **3553 total phases** = 11 × 17 × 19; the temp/phase split (e.g. 11 temp
  bands × 323 phases) is confirmable from the engine's `%s, %d temperatures` /
  `%02d: phases: %d, temp: %.1f C` debug output.
- Drive-state mix across the whole decompressed cube: **40% neutral, 19%
  white(+), 21% black(−), 18% float** — the 40% neutral is the compressibility
  and the headroom a shorter/faster variant would trade against contrast.

Each phase drives every pixel by its (source_gray → target_gray) cell via a
2-bit state (0=neutral 1=white+ 2=black− 3=float). Playing all phases for a
band = one full transition at that temperature.

### NOTE on the `get_waveform_data` API

`get_waveform_data`/`acep2_lut_init` (global struct table) is **DEAD CODE** in
this firmware — probed on-device, all mode slots null. The live path is
`EPFramebufferAcep2::swapBuffers_impl → EPFramebufferSwtcon::update →` internal
swtcon at 0x3c7f0, which consumes THIS decompressed cube. Don't build on the
get_waveform_data struct layout.

## Usage

```sh
python3 decode_eink.py FILE --decompressed   # REAL geometry & drive mix (use this)
python3 decode_eink.py FILE --stats          # compressed-container summary
python3 decode_eink.py FILE --phases         # per-token view (compressed stream)
python3 decode_eink.py FILE --compare OTHER  # how two lots differ
```

## Status / caveats

- State↔polarity labels (1=white/2=black) follow the conventional EPDC
  assignment; not yet pinned to a datasheet or measured with a scope.
- The `code`→(exact source_gray, target_gray, temperature) mapping is not fully
  resolved — it needs the two dimension counts from a live `get_waveform_data`
  call (an on-device probe reading the parsed struct), or matching record
  boundaries to the offset tables. `--phases` groups by raw `code` as a proxy.
- **Not yet tested:** authoring a modified table and feeding it via the engine's
  "Using user defined waveform file." path (trigger unknown — likely an env var
  or a file at a fixed path; candidates `EPFB_NO_AUTO_WF`, a path under
  `/var/lib/remarkable/`). That is the step that would let a shorter
  Animation-mode sequence actually drive the panel.
```
