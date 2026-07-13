# reMarkable Paper Pro display stack — reverse-engineering notes

Everything learned about how the Paper Pro (ferrari, OS 3.27.3.0, kernel 6.12,
Qt 6.8.2) drives its color Gallery-3 e-paper panel, from a deep RE session on
2026-07-13. The vendor engine is `libqsgepaper.so` (classes `EPFramebuffer` →
`EPFramebufferSwtcon` → `EPFramebufferAcep2`).

**Provenance:** all findings below were obtained independently, directly from
reMarkable's own `libqsgepaper.so` — aarch64 `objdump`/`readelf`/`strings` on a
copy pulled from a device the author owns, plus on-device black-box probing.
Nothing here is derived from `asivery/epfb-re` (a separate, independent RE of the
same library, GPLv3) — that repo was not consulted — nor from the `quill`
clean-room adapter, whose implementation deliberately stayed at the public C-ABI
boundary and did not use these internals. See this repo's README for the full
provenance statement.

All addresses are offsets into `libqsgepaper.so` as shipped on this device.

---

## 1. Architecture: software TCON over plain DRM

The "e-paper engine" is a **userspace software TCON** (`EPFramebufferSwtcon`,
color subclass `EPFramebufferAcep2`) driving **standard atomic-KMS DRM on
`/dev/dri/card0`** (dumb buffers, FB_ID plane flips, platform device
`/sys/devices/platform/cumulus-panel`). There is no sealed display ASIC in the
path — the CPU computes the waveform drive and pushes frames over DRM.

- Framebuffer is discovered by interposing the Qt `QImage(external buffer)`
  constructors and capturing the pointer the vendor engine builds
  (`probes/vendor_probe.cpp`). Geometry: **1620×2160, stride 6528, QImage
  Format_RGB32** (4 BPP, little-endian B,G,R,0xFF).
- Panel temperature from `/sys/class/hwmon/hwmon8/temp1_input` (`rm_hwmon_temp`),
  PMIC rails ±6/±12/±24 V.
- Two live drive paths exist and matter (see §5): the `Acep2` color layer sits
  **on top of** the monochrome `Swtcon` — `swapBuffers_impl` calls
  `EPFramebufferSwtcon::update` 14×.

There are TWO waveform-parse code paths in the blob and it caused real
confusion:
- `get_waveform_data` / `acep2_lut_init` (global struct table): probed on
  device (`probes/waveform_struct_probe.cpp`) → **all mode slots null**; this is a
  secondary/ACeP path that quill's takeover context does NOT populate. Don't
  build on it.
- `load_wf_data` / `getFrame` / `parse_WF`: THIS is the live path. Confirmed by
  a backtrace on a deliberate crash (`probes/init_fault_probe.cpp`): the crash was
  inside `load_wf_data` called from `EPFramebufferSwtcon::initialize`.

---

## 2. Swap API — the drive primitive

`EPFramebuffer::swapBuffers` has two overloads (both exported, both usable):

    // (A) simple rect swap — what quill's C ABI wraps today:
    swapBuffers(QRect, EPContentType, EPScreenMode, QFlags<UpdateFlag>) -> ulong

    // (B) region + per-region mode map — MORE POWERFUL, not yet in quill's C ABI:
    swapBuffers(QRegion, EPContentMap, EPScreenModeMap, QFlags<UpdateFlag>) -> ulong

**EPScreenMode enum** (decoded from `EPScreenModeMap::dump()` slot order):
`0=Pen 1=Mono 2=Animation 3=UI 4=Content 5=Sleep`. `uiScreenMode = 4`.

**EPContentType**: `0=mono 1=grayscale 2=color`. (Quill's `QUILL_CONTENT_COLOR=1`
is actually the *grayscale* hint; color renders anyway via the mode.)

**UpdateFlag bits** (probed, `probes/content_flags_probe.cpp`): bit `0x01` =
CompleteRefresh (promotes to a full-panel flash). Bit `0x04` changes the drive
(373 ms → 634 ms, a per-swap anti-ghost/full-transition knob). Bits
0x02/0x08/0x10 no effect.

**Return value** is a swap token (observed constant `2`), NOT a completion
handle. There is no per-swap completion query on this overload.

### Measured `sync()` completion times (300×300 rect, stock waveform)

`EPFramebufferSwtcon::sync()` (@0x384a0 → internal @0x397f0) is a real wait — a
`usleep` spin-loop polling the queue-drain field `[x20,#72]`. Times:

| EPScreenMode | sync() time |
|---|---|
| 0 Pen | 372 ms |
| 1 Mono | 634 ms |
| 2 Animation | **304 ms (fastest)** |
| 3 UI | 630 ms |
| 4 Content | **1086 ms (slowest)** |
| 5 Sleep | 627 ms |

Full-panel Content full-refresh (`full=1`) ≈ 1.10 s. `swap()` itself is
non-blocking (~1–16 ms).

### The engine already does concurrent/coalesced regional drive

Load-bearing measurements (`probes/region_sync_probe.cpp`) — this is Wenting-style
scheduling that the engine ALREADY implements:

- **16 disjoint rects complete in the same wall-time as 1 big rect** → regions
  drive concurrently; no global update serialization.
- **120 rapid same-rect swaps drain in 358 ms, not 120×350 ms** → in-flight
  updates are coalesced / re-targeted, not queued.
- Sustains **500+ swaps/sec** issue rate. No pixel diffing (a no-change swap
  still drives ~375 ms).
- The QRegion + per-region-mode overload (B) works: drove a mono checkerboard at
  Pen mode and color bars at Content mode in ONE swap call.

---

## 3. Waveform files (`.eink`) — container + codec (SOLVED, byte-exact)

`/usr/share/remarkable/` ships **314** per-panel-lot `.eink` files; the engine
matches one to the glass at boot by decoding the EPD serial (`wf_search`, panel
FPL lot + TFT id). This device: `GAL3_AAB0B6_ID2411_..._TC.eink` (fpl AAB0B6,
tft C0F). All 314 are copied into `tooling/` (files you pull from your own device).

**Canonical decoder/encoder: `tooling/eink_codec.py`** — round-trips
byte-for-byte (`eink_encode(eink_decode(f)[0], hdr) == f`, verified).

Format = **XOR-obfuscation → 16-byte header → custom LZ** (from `Decompress`
@0x5c4f0 + caller `acep2_lut_init` @0x5bf10):

1. **De-XOR**: every file byte `^ 0x08`. (This is why raw files look full of
   `0x08` — those are `0x00` after de-XOR.)
2. **16-byte big-endian header**: `[0:4]`=compressed payload len (=filelen−16),
   `[4:8]`=magic `0x01000000`, `[9]`=format marker `2`.
3. **LZ payload** from de-XORed offset 16. 4-byte groups
   `[dist_lo, dist_hi, count, literal]`: `dist = lo|hi<<8` (encoder window ≤
   1024), `count` 1..100 with **count ≤ dist** (non-overlapping copies); if
   count≠0 copy `count` bytes from `cursor−dist`, then always emit the literal.
   The vendor decompressor's copy uses a 32-bit unsigned source index — an
   out-of-window back-ref reads ~4 GiB out of bounds, so the encoder must never
   emit `dist > cursor`.

Decompressed size **553207 bytes** (NOT the 909635 an earlier wrong port
produced — that port skipped the XOR + 16-byte header). The **1 MiB decompressed
buffer** is a hard ceiling (writes are bounds-checked at 0x100000).

The greedy encoder is correct but slow (~36 s/file) — see
`tooling/eink_codec.py`. A hash-indexed speedup was attempted but not
byte-exact; not worth the risk since 36 s is fine for a few candidates.

---

## 4. Waveform structure (decompressed 553207-byte buffer)

Fully decoded — canonical dumper: **`tooling/decode_report.py`**. Phase
counter is an exact port of `getFrame` @0x5ba08 (`decode_phases.py`);
independent full page-expansion cross-checks it (`decode_expand_full.py`).

**Header:** `dec[4:8]`=total size, `dec[36]`=format byte (`&0xc==4` →
phases_per_page=1024=32×32; `&3==1` → bits=4), `dec[37]`=8 modes,
`dec[38]`=8 (→ 9 temps), `dec[40]`=`0xff` band-end sentinel (`s1`),
`dec[41]`=`0xfc` run escape (`s2`), `dec[32:35]`=0x68 (L1 table offset),
`dec[0x30:0x3a]`= 10 temperature thresholds `[0,7,13,18,22,28,33,38,43,50]°C`,
length-prefixed panel-name string at `0x3c`.

**Two-level offset table (absolute byte offsets into the decompressed buffer):**
- **L1 @ 0x68**: 8 u24 entries (one per MODE) → each points to that mode's L2.
- **L2 @ dec+L1[m]**: 9 u24 entries (one per TEMPERATURE) → each = a
  (mode,temp) band's start byte.
- 8 modes × 9 temps = 72 logical bands (mode 0 shares one band across temps).

**Band data = variable-length RLE**, NOT fixed bytes/phase. A band is a stream
of 2-byte `[value, count]` groups (each = count+1 samples), plus `0xfc<body>0xfc`
run escapes, terminated by `0xff`. Each byte packs 2 samples (bits=4). A phase =
1024 samples = a 32×32 (from_gray → to_gray) transition matrix. Phase index =
`(w13 + samples) // 1024`.

**Phase counts per (mode, temp)** — the actual drive lengths:

    mode 0 (init):   161 every temp
    mode 1:          384 377 253 202 168 171 184 180 186
    mode 2:          713 687 574 390 297 342 392 364 367
    mode 3:          296 273 191 135 119 116 115  96  91
    mode 4:          255 245 181 142 114 114 120  86  89
    mode 5:          621 650 456 363 282 318 320 297 294
    mode 6:         1264 984 769 643 638 619 677 645 633
    mode 7:           16  19  19  19  19  19  18  18  18

Temperature selects the column: at room temp (~26°C) the engine uses **T4**.

Drive-state mix across the whole cube: ~40% neutral / 19% white+ / 21% black− /
18% float. Physics analysis (`physics_analysis.json`, `SPEED_TRANSFORMS.md`)
found **no free "settle tail"** — DC balance is delivered by interspersed
opposite-sign pulse pairs throughout, not a parkable neutral tail, so every phase
cut trades ~1:1 against contrast.

---

## 5. EPScreenMode ↔ waveform-mode mapping (the critical gotcha)

**The `EPScreenMode` you pass to `swapBuffers` is NOT the waveform-file mode
index.** `swapBuffers_impl` (@0x35788+) HARDCODES the waveform mode it passes to
`EPFramebufferSwtcon::update` per content branch. Decoded call sites use
waveform modes **2, 5, 6, 7**:

- Content full-panel refresh → **waveform mode 6** (the longest drive).
- Fast / mono paths → waveform mode 2.
- Branch selection is gated by content/ghost flags (`tbz w1,#0`), not a simple
  mode argument.

Consequence: editing waveform-file mode 4 is a **no-op** — nothing drives it.
This wasted several device iterations before it was found.

---

## 6. Editing waveforms: the transform, and why timing tests were blind

**`tooling/wf_transform.py`** — RLE-aware phase truncation. Drops the last N
phases of a (mode,temp) band and fixes ALL structure:
- parses the band via the verified `getFrame` port,
- snaps the cut to a **true byte-accurate group boundary** (`true_boundaries()`)
  so it never slices mid-run — this was the crash fix (cutting inside a `0xfc`
  run left an unmatched escape → `load_wf_data` wrote past the
  `(getFrame+1)`-page allocation → SIGSEGV at `load_wf_data+0x2a4`),
- re-emits the `0xff` sentinel, decrements every downstream L1/L2 offset by the
  bytes removed, fixes the total-size field, self-verifies, round-trips the
  codec. **`tooling/make_candidate.py`** applies it across all 9 temps of a
  mode.

**Driving a modified table**: `/usr` is read-only, so bind-mount over the panel
file during takeover: `mount --bind cand.eink /usr/share/remarkable/GAL3_...eink`
(fully reversible; harness `scripts/` + device `/home/root/quill/wf_fulltest.sh`,
`film.sh`). Verified: a stock-file copy bind-mounted = identical behavior.

**Result of all timing tests (6 device runs): NO software-observable speedup.**
- `sync()` time is unchanged by phase-count truncation (even mode 6 cut to 35%).
- Free-running flip throughput is IDENTICAL stock vs truncated (~10.3 flips/sec;
  `probes/fliploop_probe.cpp`) — the ~97 ms/flip is submission overhead, not
  waveform length.
- `sync()` waits on queue-drain scheduled per swap-CONFIG (mode + flags +
  region), not physical phase playback. The generator/vsync threads run at a
  fixed clock.

**Conclusion: no software instrument here can observe a waveform speedup.** A
shorter waveform IS being driven; only a camera/photodiode on the glass can
measure the physical ink-appearance latency. Filming harness is staged
(`film.sh` on device) but the physical measurement is unrun.

---

## 7. Where the real leverage is: SCHEDULING, not shorter waveforms

Wenting Zhang's Modos/Caster innovation is **per-pixel scheduling with no global
update timer** — not faster waveforms. The Paper Pro engine ALREADY implements
the hard part (§2: concurrent regional drive, in-flight coalescing). The
region + per-region-mode overload (B) is proven working but **not yet exposed in
quill's C ABI** (the probe called it via raw `dlsym`).

The well-scoped build (pure software on the C ABI, no waveform hacking):
1. Add `quill_swap_region(rects[], modes[], n)` wrapping overload (B).
2. Build a per-tile dirty-state scheduler: fire each tile's update the instant it
   changes with the right mode; never block a fresh change behind an in-flight
   one; pace on `sync()` completion.
3. Wire into porthole (extend its `swap.rs` scheduler) / meridian.

This is Wenting's scheduling layer in userspace — the actual innovation,
reachable today.

---

## Probe & script index

On-device probes (`probes/`, built against the reMarkable SDK + your own
`libqsgepaper.so`, run under a takeover harness with xochitl stopped):
- `region_sync_probe.cpp` — per-mode sync timing, concurrent-region test,
  QRegion+mode-map swap. **The foundational measurement probe.**
- `content_flags_probe.cpp` — EPContentType + UpdateFlag bit sweep.
- `waveform_struct_probe.cpp` — dumps the (dead) get_waveform_data table.
- `decompress_oracle.cpp` — calls the vendor `Decompress` via dlopen (crashes
  standalone; used to catch the fault address that revealed the header/XOR).
- `getframe_probe.cpp` — calls exported `getFrame` post-init (returns 0 = the
  global isn't populated in takeover; how we learned there are two parse paths).
- `init_fault_probe.cpp` — quill_init with SIGSEGV backtrace handler; **located
  the crash at `load_wf_data+0x2a4`**.
- `wf_quality_probe.cpp` — gray-ramp + ghost-test pattern for A/B photos.
- `film_probe.cpp` / `fliploop_probe.cpp` — filming rigs (isolated flips /
  free-running loop).

Waveform analysis (`tooling/` (files you pull from your own device)):
- **`eink_codec.py`** — canonical byte-exact codec. (Supersedes `wf_codec.py`,
  `wf_tool.py`.)
- **`decode_report.py`** — canonical structure dump. Supporting:
  `decode_final.py`, `decode_phases.py`, `decode_expand_full.py`,
  `decode_page_layout.py`.
- **`wf_transform.py`** + **`make_candidate.py`** — the truncation transform.
- `decode_eink.py` — earlier decoder (pre-codec; operates on compressed bytes,
  partly superseded but has the `--decompressed` view).
- `CODEC.md`, `README.md`, `SPEED_TRANSFORMS.md`, `OOB_FINDING.md`,
  `physics_analysis.json` — narrative docs from the session.
- `analyze_*.py`, `test_layout*.py`, `lwf_sim.py`, `final_structure.py`,
  `compare_readouts.py`, `verify_candidates.py`, `per_transition_full.py` —
  exploratory scripts (kept for provenance; `lwf_sim.py` had a bug, superseded
  by the `true_boundaries()` approach in `wf_transform.py`).
