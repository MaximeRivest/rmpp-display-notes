# reMarkable Gallery-3 `.eink` codec (SOLVED, byte-exact)

`eink_codec.py` decodes and re-encodes `.eink` waveform files **byte-for-byte**
(verified: `eink_encode(eink_decode(f)[0], f[:16]) == f`).

## The format (from `Decompress` @0x5c4f0 + caller `acep2_lut_init` @0x5bf10)

The `.eink` file is: **XOR-obfuscated + 16-byte header + custom LZ**.

1. **De-XOR**: every byte `^ 0x08`. (This is why raw files look full of `0x08`
   framing bytes — those are `0x00` after de-XOR.)
2. **16-byte big-endian header** (on the de-XORed buffer):
   - `[0:4]` = compressed payload length (`== filelen - 16`)
   - `[4:8]` = magic/version, native word `0x01000000` (BE value 1)
   - `[9]`   = format marker, must be `2`
3. **LZ payload** starts at de-XORed offset 16. Groups of 4 bytes
   `[dist_lo, dist_hi, count, literal]`:
   - `dist = dist_lo | dist_hi<<8` (encoder uses a **1024-byte sliding window**)
   - `count` in 1..100, constraint **`count <= dist`** (non-overlapping copies)
   - if `count != 0`: copy `count` bytes from `(cursor - dist)`, then
   - always emit the `literal` byte
   - final group may be 3 bytes (trailing copy, no literal) when
     `payload_len % 4 == 3`
   - The vendor decompressor's copy uses a 32-bit unsigned source index; an
     out-of-window back-reference would read far out of bounds. The encoder
     never emits `dist > cursor`, so valid files never trigger it.

## Why the earlier attempts failed

The first port decoded the **raw file from offset 0** without de-XOR and without
skipping the 16-byte header, treating header bytes as LZ groups. That produced
2035 out-of-bounds back-references and a wrong 909635-byte output. The true
decompressed size is **553207 bytes**. (This also invalidates any geometry
analysis done on the 909635 data — redo on 553207.)

## Decompressed structure (553207 bytes)

- Header, then a **length-prefixed panel-name string**
  `+GAL3_AAB0B6_ID2411_AC118TC1F2_AD1004-LHA_TC` (`+` = 0x2b = length 43).
- A **u32-LE offset table** (~0x67) into the waveform payload: ~10–11 entries
  (0x8c0f, 0xdd8c, 0x12edd, … 0x35afb) then a plateau = **the per-temperature
  band offset table**. Consecutive offsets differ ~20 800 bytes ⇒ ~20 KB/band.
- Drive data is 2-bit-packed (0=neutral 1=white+ 2=black− 3=float).

## API

```python
import eink_codec as c
raw, hdr16 = c.eink_decode(open(path, 'rb').read())   # -> (decompressed_bytes, header)
newfile     = c.eink_encode(modified_raw, hdr16)       # -> byte-valid .eink
```

Verified byte-exact on the stock file and a broad sample of the 314 shipped
tables.
