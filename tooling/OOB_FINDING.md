# Critical decompressor finding (2026-07-13)

The naive 4-byte-group decompressor has **2035 out-of-bounds back-references**,
ALL in the first ~3080 output bytes, when output buffer is empty. Back-ref
distances cluster tightly: min=2048, max=3080, median=2185 (2048 = 2^11).

This proves the simple "group [dist_lo,dist_hi,copy_len,literal], copy from
out[len-dist]" model is WRONG at the start. Two candidate explanations for the
reversers/synthesizer to resolve:

1. The 1MB output buffer is PRE-INITIALIZED with something (previous waveform?
   a fixed pattern? the header copied in first?) so early back-refs are valid.
   (Zero-prefill tested: gives 932774 bytes, doesn't factor to 67+N*256, starts
   with zeros — REJECTED.)

2. The group model / control-byte interpretation is wrong. b2 may not be an
   unconditional copy count. First group of our file: b0=08 b1=0c b2=33 b3=df
   => my model says "copy 51 bytes from dist 3080" at output pos 0 (impossible).
   So either b2=0x33 is NOT a copy count here, or the first bytes are a header
   consumed differently, or dist has a different formula.

The distance clustering at 2048-3080 ~= 8-12 phases (256 B each) is real
structure (waveforms repeat similar phases 8-12 apart), so back-refs ARE used
meaningfully once the buffer fills — the model is only wrong at the START.

RESOLUTION NEEDED: exact Decompress semantics for the first groups. The correct
decompressed length is 909631 or 909635 (both seen); 909635 = 67 + 3553*256.

## DECISIVE on-device evidence (2026-07-13)

Called the REAL vendor Decompress via dlopen with a SIGSEGV fault-address
handler. Result:
  dst = 0xffff792b5010
  SIGSEGV reading 0x10000792b4408   (delta from dst = 0xfffff3f8 = -3080 in low32)

The fault address has **bit 48+ SET** (0x1_0000_xxxx): the vendor addresses the
buffer as [x2 + x_packed] where x_packed = (COUNT << 32) | offset. The high 32
bits (the running write-count / cursor) are NOT masked off before use as an
address. So a standalone call with a plain buffer pointer faults because the
real caller must pass a dst pointer PRE-BIASED to cancel the <<32 term, OR the
copy source/dest use only the low 32 bits via a uxtw/w-register and my
simulation of which register is the address is wrong.

Concretely: the low-32 delta is -3080 = -(first back-ref distance). So on the
FIRST group the read is dst + (something<<32) - 3080. The <<32 part is the bug
in a naive standalone call.

IMPLICATION FOR THE COMPRESSOR: we do NOT need to call Decompress. We need a
Python model that (a) decompresses the stock file to exactly 909631/909635
bytes with the right content, and (b) whose inverse compress() produces bytes
the DEVICE accepts (verified only by bind-mount, not by standalone Decompress).
The standalone-call crash is a calling-convention artifact, NOT a sign our
group model is wrong — the group model may still be right; only the address
packing differs. Focus: get compress() such that a bind-mounted round-trip of
the STOCK table loads without "Failed to initialize SWTCON".

## FULLY RESOLVED: the LZ stream does NOT start at file byte 0

Exact Decompress addressing (confirmed from disasm 0x5c548/0x5c558):
  copy load : ldrb w16, [x2, w14 uxtw]   where w14 = cursor(low32) - dist
  copy store: strb w16, [x2, x15]        where x15 = cursor = x12>>32
The load uses a 32-bit UNSIGNED index. So cursor - dist when negative becomes
~0xfffff3f8, reading x2+~4GB. DecompressBuffMalloc just malloc(0x100000)=1MB.
=> A first group that is a back-reference (dist>0, count>0) at cursor 0 MUST
   fault. Group 0 of the stock file (08 0c 33 df) has b2=0x33=51 (count) and
   dist=0x0c08=3080 -> it WOULD fault on device too.

CONCLUSION: byte 0 of the .eink file is NOT the first LZ group. There is a
CONTAINER HEADER (magic 08 0c + fields) before the compressed stream. The
swtcon caller passes Decompress(src + HDR_OFF, ...), not src. Our whole
"4-byte groups from offset 0" model was decoding the header AS groups, which is
why OOB appeared and why re-encoding failed.

ACTION FOR SYNTHESIZER: find HDR_OFF (the offset where the real LZ stream
starts). Likely the header encodes: magic (08 0c), the decompressed size, temp
count, phase counts, per-band offsets — the same fields the swtcon prints
("%d temperatures", "phases: %d"). Decompress from HDR_OFF with an empty window
(cursor 0) and back-refs should all be in-bounds. Then decompressed size should
be a clean 67 + N*256 (or the header may be INSIDE the decompressed stream —
resolve by finding HDR_OFF that yields zero OOB).
