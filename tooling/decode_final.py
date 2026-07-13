#!/usr/bin/env python3
"""
Definitive decode of the reMarkable Paper Pro Gallery-3 .eink decompressed structure.
Ground truth from libqsgepaper.so disassembly:
  parse_WF @0x5bae8, load_wf_data @0x5bbf8, acep2_lut_init @0x5bf10,
  getFrame @0x5ba08, get_waveform_data @0x5c2d0, acep2_lut_new_image @0x5c158.
"""
import eink_codec as c
import struct

TARGET = '/home/maxime/Projects/remarkable_customization/waveforms/GAL3_AAB0B6_ID2411_AC118TC1F2_AD1004-LHA_TC.eink'
dec, hdr = c.eink_decode(open(TARGET, 'rb').read())
N = len(dec)
def u32(o): return struct.unpack('<I', dec[o:o+4])[0]
def u16(o): return struct.unpack('<H', dec[o:o+2])[0]
def u24(o): return u32(o) & 0xffffff

print("="*70)
print("DECOMPRESSED SIZE:", N, hex(N))
print("="*70)

# ---- HEADER (per parse_WF / load_wf_data field reads; x9/x23 = dec base) ----
print("\n--- HEADER ---")
print(f"dec[0:4]  = {dec[0:4].hex()}  (BE-swapped at load to u32; pre-swap raw)")
print(f"dec[4:8]  = {dec[4:8].hex()}  u32LE={u32(4):#x} = {u32(4)} == N? {u32(4)==N}  <- TOTAL SIZE")
print(f"dec[8:12] = {dec[8:12].hex()} u32LE={u32(8)}  (payload/body length hint)")
print(f"dec[9]    = {dec[9]:#x}  (=2 format marker, checked by acep2_lut_init)")
print(f"dec[0x0c] = {dec[0x0c]}  dec[0x0e:0x10]=u16 {u16(0x0e)}  (panel geometry: 33 x 402?)")
print(f"dec[0x10:0x18] = {dec[0x10:0x18].hex()}  (panel/lot id bytes)")
print(f"dec[0x18] = {dec[0x18]}   dec[0x1c]={dec[0x1c]}  dec[0x1f]={dec[0x1f]}")

d36 = dec[36]
ppp = 1024 if (d36 & 0xc) == 4 else 256
bits = 4 if (d36 & 0x3) == 1 else 2
print(f"\ndec[36] = {d36:#04x} ({d36})  <- FORMAT byte")
print(f"   (dec[36] & 0x0c)={d36&0xc:#x} -> phases_per_page = {ppp}")
print(f"   (dec[36] & 0x03)={d36&0x3:#x} -> bits = {bits}")
d37, d38 = dec[37], dec[38]
print(f"dec[37] = {d37}  <- MODE count (inner loop bound; L1 entries used)")
print(f"dec[38] = {d38}  <- 'temperatures' arg (outer loop bound); temps used = 0..{d38} = {d38+1}")
print(f"dec[40] = {dec[40]:#04x}  <- sentinel byte 1 (used in getFrame/load_wf_data)")
print(f"dec[41] = {dec[41]:#04x}  <- sentinel byte 2 (RLE/phase control, = 0xfc)")
base1 = u24(0x20)
print(f"dec[32:35] u24 = {base1:#x}  <- offset to L1 (per-mode) table  [x9,#32]")

# temperature threshold table
print("\n--- TEMPERATURE TABLE @0x30 ---")
temps = list(dec[0x30:0x3a])
print(f"dec[0x30:0x3a] = {temps}  ({len(temps)} thresholds, deg C)")
print(f"dec[0x3a] = {dec[0x3a]:#x} (0xfc sentinel)  dec[0x3b] = {dec[0x3b]:#x} (name len=43)")

# name
name_len = dec[0x3b]
name = dec[0x3c:0x3c+name_len].decode()
print(f"\n--- NAME @0x3c ---  len={name_len}: '{name}'")

# ---- L1 / L2 offset tables ----
print("\n" + "="*70)
print("TWO-LEVEL OFFSET TABLE (the real 'offset table')")
print("="*70)
print(f"L1 @ {base1:#x} : {d37} entries (mode index 0..{d37-1}), stride 4, u24 each")
NMODES = d37
NTEMPS = d38 + 1
MODE_NAMES = {0:"(null/init)",1:"Pen?",2:"Mono?",3:"Animation?",4:"UI?",5:"Content?",6:"?",7:"Sleep?"}
matrix = []
for m in range(NMODES):
    l1 = u24(base1 + 4*m)
    row = [u24(l1 + 4*t) for t in range(NTEMPS)]
    matrix.append((m, l1, row))
    print(f"  L1[{m}]={l1:#06x} -> L2 offsets per temp: " + " ".join(f"{v:#07x}" for v in row))

# Band ranges: all offsets sorted define band boundaries (drive data region = [min, N))
alloffs = sorted(set(v for _,_,row in matrix for v in row)) + [N]
print(f"\nDrive-data region: {alloffs[0]:#x} .. {N:#x}  ({N-alloffs[0]} bytes)")
print(f"Distinct band-start offsets: {len(alloffs)-1}")

# Map each (mode,temp) to its [start,end) using next distinct offset
def band_end(start):
    for v in alloffs:
        if v > start:
            return v
    return N
print("\n--- (mode,temp) BAND BYTE RANGES ---")
for m,l1,row in matrix:
    if m == 0:
        s = row[0]; e = band_end(s)
        print(f"mode {m} {MODE_NAMES.get(m,''):11}: all temps share [{s:#07x},{e:#07x}) size={e-s}")
        continue
    print(f"mode {m} {MODE_NAMES.get(m,''):11}:")
    for t in range(NTEMPS):
        s = row[t]; e = band_end(s)
        print(f"    temp[{t}] (<= {temps[t] if t<len(temps) else '?'}C): [{s:#07x}, {e:#07x})  size={e-s}")

print("\nNOTE: reading u32-LE at 0x67 (off-by-one from real base 0x68) yields the")
print("spurious 0x8c0f/0xdd8c/... sequence the task quoted. Real base is 0x68 (L1).")
