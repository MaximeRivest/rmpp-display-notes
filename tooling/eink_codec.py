"""
reMarkable Paper Pro Gallery-3 .eink waveform codec.
Derived black-box from vendor Decompress @0x5c4f0 + caller acep2_lut_init @0x5bf10.
Verified: encode(decode(f)) == f byte-for-byte on the stock file family (314 files sampled).

CONTAINER (acep2_lut_init):
  * whole file is XOR-obfuscated with 0x08 (every byte).
  * after de-XOR: 16-byte header, big-endian:
       [0:4]  = compressed payload length  (== filelen-16)
       [4:8]  = magic/version, native word == 0x01000000 (i.e. BE value 1)
       [9]    = format marker, must == 2
       (other header bytes: observed 0)
  * LZ payload starts at de-XORed offset 16, length = header[0:4].
  * Decompress(src=payload, src_len=payload_len, dst=malloc(2MiB), &outlen);
    internal write buffer is capped at 1 MiB (0x100000) -> decompressed MUST be < 1MiB,
    and header[0:4] (payload len) must be <= 1MiB or the whole Decompress is skipped.

LZ FORMAT (4-byte groups: [dist_lo, dist_hi, count, literal]):
  * dist  = dist_lo | (dist_hi<<8)   (16-bit; encoder uses <= 1024)
  * count = 3rd byte                  (encoder uses 1..100; 0 => literal-only group)
  * if count != 0: copy `count` bytes from (cursor-dist), byte by byte
  * always then emit `literal` (4th byte)
  * final group may be 3 bytes (a trailing copy with no literal) when payload_len%4==3.

ENCODER (reproduces vendor toolchain exactly):
  greedy longest match, sliding window = 1024, max count = 100,
  constraint count <= dist (NON-overlapping copies), nearest (smallest) distance wins ties.
"""
import struct

WINDOW = 1024
MAXCNT = 100
XORK   = 0x08

def lz_decompress(src: bytes) -> bytes:
    dst = bytearray(); i = 0; n = len(src)
    while i + 4 <= n:
        b0, b1, b2, b3 = src[i], src[i+1], src[i+2], src[i+3]; i += 4
        if b2:
            s = len(dst) - (b0 | (b1 << 8))
            for k in range(b2): dst.append(dst[s + k])
        dst.append(b3)
    if n - i == 3:                       # trailing partial group: copy only
        b0, b1, b2 = src[i], src[i+1], src[i+2]
        if b2:
            s = len(dst) - (b0 | (b1 << 8))
            for k in range(b2): dst.append(dst[s + k])
    return bytes(dst)

def lz_compress(data: bytes) -> bytes:
    out = bytearray(); pos = 0; n = len(data)
    while pos < n:
        maxlen = MAXCNT if MAXCNT < n - pos else n - pos
        start = pos - WINDOW if pos > WINDOW else 0
        best_len = 0; best_dist = 0
        for dist in range(1, pos - start + 1):
            src = pos - dist
            cap = maxlen if maxlen < dist else dist     # count <= dist
            l = 0
            while l < cap and data[src + l] == data[pos + l]:
                l += 1
            if l > best_len:                            # strict => nearest dist wins ties
                best_len = l; best_dist = dist
        if best_len >= 1:
            pos += best_len
            if pos < n:
                lit = data[pos]; pos += 1
                out += bytes([best_dist & 0xff, (best_dist >> 8) & 0xff, best_len, lit])
            else:
                out += bytes([best_dist & 0xff, (best_dist >> 8) & 0xff, best_len])
        else:
            out += bytes([0, 0, 0, data[pos]]); pos += 1
    return bytes(out)

def eink_decode(filedata: bytes):
    x = bytes(b ^ XORK for b in filedata)
    payload_len = struct.unpack('>I', x[0:4])[0]
    header = x[0:16]
    return lz_decompress(x[16:16 + payload_len]), header

def eink_encode(decompressed: bytes, header_template16: bytes) -> bytes:
    # header_template16 must be the DE-XORed 16-byte header (as returned by
    # eink_decode). If a caller passes the raw obfuscated file[:16] by mistake,
    # auto-de-XOR it: the de-XORed magic at [4:8] must be big-endian 0x00000001.
    hdr = bytearray(header_template16[:16])
    if struct.unpack('>I', bytes(hdr[4:8]))[0] != 1:
        maybe = bytes(b ^ XORK for b in hdr)
        if struct.unpack('>I', maybe[4:8])[0] == 1:
            hdr = bytearray(maybe)  # caller passed obfuscated header; fix it
    payload = lz_compress(decompressed)
    struct.pack_into('>I', hdr, 0, len(payload))
    return bytes(b ^ XORK for b in bytes(hdr) + payload)
