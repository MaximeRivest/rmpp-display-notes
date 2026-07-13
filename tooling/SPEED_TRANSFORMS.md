# Speed transforms for the rMPP Gallery-3 waveform

Result of the physics analysis (two independent mappers + design synthesis,
2026-07-13). Full data in `physics_analysis.json`.

## Band structure (confirmed)

The 3553 phases split into **11 temperature bands of 323 phases each**
(11 × 323 = 3553; 323 = 17 × 19). Evidence: an F-statistic on per-phase neutral
counts peaks decisively at 11 bands (F=825) vs the other divisors 17 (F=554) and
19 (F=556); Hamming distance between consecutive phase-frames spikes at all ten
323-phase boundaries. Bands 0–7 are a flat plateau (~610–640 active cells/1024);
bands 8–10 progressively quieter (warm/cold-end temperature trend). Phase ranges:
band k = phases [k·323 .. k·323+322].

## The key negative result: NO free settle tail

There is **no drive-then-settle envelope** to exploit cheaply. Every phase in
every band actively drives ≥365/1024 cells; the median cell's last real drive is
essentially the band's final phase. DC balance is delivered by **interspersed
opposite-sign pulse pairs throughout the band**, not a parkable neutral tail. So
every phase you cut trades ~1:1 against contrast / DC balance. There is no
zero-cost speedup on this file.

Two documented dead ends (do NOT ship): dropping "band 10" as if it were a
settle band (it's a full temperature waveform — removing it plays the wrong
temperature), and any per-position drive/settle boundary scheme (none exists).

## CAVEAT: cell→transition mapping is not naive

Both mappers found the cell index does **not** map as `from*32 + to`: diagonal
(no-change) cells show a `gray % 4` periodicity in drive activity that a real
transition matrix wouldn't have. So per-transition edits are unsafe until the
true mapping is known. **Whole-phase truncation (below) is mapping-agnostic and
therefore the safe lever.**

## Ranked transforms (safest first)

| # | transform | phases cut | speedup | contrast cost | risk |
|---|-----------|-----------|---------|---------------|------|
| **T1** | drop last **5** phases of each band | 1.5% | ~16 ms/band | ~1.5%, blacks a hair lighter | lowest — ship first |
| T2 | drop last 16 phases/band | 5% | ~54 ms | ~4.9%, blacks lighter | low–moderate |
| T3 | drop last 32 phases/band | 10% | ~108 ms | ~9.8%, ceiling for tail cut | moderate |
| T4 | drop every 16th phase | 6.5% | ~71 ms | ~6.5% uniform fade | moderate |
| T5 | drop every 8th phase | 12.7% | ~138 ms | ~12.7% fade | moderate–high |
| T6 | play every 3rd phase | 66% | band→~363 ms | grays collapse | preview-only |

Band phase indices for T1: band k drops phases `k·323+318 .. k·323+322`.

## Blocked on the compressor

Applying any of these needs a **byte-exact `.eink` re-compressor**. The current
decompressor port is NOT exact (see `OOB_FINDING.md`): it produces 2035
out-of-bounds back-references in the first ~3 KB because file byte 0 is not the
start of the LZ stream (there is a container header, or the copy semantics use
the reused 1 MiB buffer differently). Until compress()/decompress() round-trip
the stock file byte-for-byte AND a bind-mounted stock re-encode loads without
"Failed to initialize SWTCON", these transforms cannot be driven. That codec is
the one remaining gate.
