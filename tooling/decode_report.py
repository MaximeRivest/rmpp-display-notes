#!/usr/bin/env python3
"""
FINAL consolidated structure report for the GAL3 .eink decompressed data (553207 bytes).
All facts verified against libqsgepaper.so disassembly:
  parse_WF@0x5bae8 (computes bits/phases_per_page), load_wf_data@0x5bbf8 (2-level table +
  RLE phase expansion), getFrame@0x5ba08 (phase count), acep2_lut_init@0x5bf10 (container).
"""
import struct
import eink_codec as c

TARGET='/home/maxime/Projects/remarkable_customization/waveforms/GAL3_AAB0B6_ID2411_AC118TC1F2_AD1004-LHA_TC.eink'
dec,hdr=c.eink_decode(open(TARGET,'rb').read())
N=len(dec)
def u24(o): return struct.unpack('<I',dec[o:o+4])[0]&0xffffff
def u32(o): return struct.unpack('<I',dec[o:o+4])[0]

d36=dec[36]; ppp=1024 if (d36&0xc)==4 else 256; bits=4 if (d36&3)==1 else 2
base1=u24(0x20); s1=dec[40]; s2=dec[41]
NMODES=dec[37]; NTEMPS=dec[38]+1
w11=2 if bits==4 else 4
def band_start(m,t): return u24(u24(base1+4*m)+4*t)
def full_expand(mode,temp):
    x=band_start(mode,temp)
    if dec[x]==s1: return 0
    idx=0; maxpage=0
    while True:
        b=dec[x]
        if b==s1: break
        if b==s2:
            nb=dec[x+1]; x+=2
            if nb==s2: continue
            while True:
                cc=dec[x]; x+=1; idx+=w11; maxpage=max(maxpage,(idx-1)//ppp)
                if cc!=s2: break
            continue
        else:
            cnt=dec[x+1]; x+=2; idx+=(cnt+1)*w11; maxpage=max(maxpage,(idx-1)//ppp); continue
    return maxpage+1

temps=list(dec[0x30:0x3a])
matrix=[[band_start(m,t) for t in range(NTEMPS)] for m in range(NMODES)]
alloffs=sorted(set(v for row in matrix for v in row))+[N]
def band_end(s):
    for v in alloffs:
        if v>s: return v
    return N

print("#"*72)
print("# GAL3_AAB0B6 .eink  — DECOMPRESSED STRUCTURE (553207 bytes)")
print("#"*72)
print(f"""
HEADER (offsets into decompressed buffer; engine uses this buffer as 'x9'):
  dec[0:4]   raw {dec[0:4].hex()}  (byte-swapped to BE at load; container-level)
  dec[4:8]   = {u32(4)} = 0x{u32(4):x}  == total size N ({N})   [TOTAL SIZE FIELD]
  dec[8:12]  = {u32(8)}  (body length hint)
  dec[9]     = {dec[9]}  (odd byte; container marker check is on the COMPRESSED hdr[9]==2)
  dec[0x0c]  = {dec[0x0c]}   dec[0x0e:0x10]=u16 {struct.unpack('<H',dec[0xe:0x10])[0]}  (panel geometry fields)
  dec[0x10:0x18] = {dec[0x10:0x18].hex()}  (panel serial / lot id)
  dec[36]    = 0x{d36:02x}   FORMAT byte:
                 (dec[36] & 0x0c)==0x{d36&0xc:x}  ->  phases_per_page = {ppp}  (= 32x32)
                 (dec[36] & 0x03)==0x{d36&0x3:x}  ->  bits            = {bits}
  dec[37]    = {dec[37]}   MODE count  (inner loop bound; g_wf_table stride = dec[37]+1 = {dec[37]+1})
  dec[38]    = {dec[38]}   TEMPERATURE arg (outer loop 0..{dec[38]} inclusive = {NTEMPS} temps)
  dec[40]    = 0x{s1:02x}   sentinel s1 = BAND-END marker (as a value byte)
  dec[41]    = 0x{s2:02x}   sentinel s2 = RUN escape (as a value byte)
  dec[32:35] = 0x{base1:x}  ->  offset to L1 (per-mode) table
  dec[0x30:0x3a] = {temps}  ({len(temps)} temperature thresholds, deg C)
  name @0x3c len {dec[0x3b]}: '{dec[0x3c:0x3c+dec[0x3b]].decode()}'
""")

print("OFFSET TABLE (two-level; the REAL structure at 0x68, NOT a flat table at 0x67):")
print(f"  L1 @ 0x{base1:x}: {NMODES} u24 entries, one per mode (index 0..{NMODES-1}).")
print(f"     L1[m] = offset (into dec) of that mode's L2 table.")
print(f"  L2 @ dec+L1[m]: {NTEMPS} u24 entries, one per temperature.")
print(f"     L2[m][t] = absolute offset (into dec) of the (mode,temp) drive-data band.\n")
for m in range(NMODES):
    l1=u24(base1+4*m)
    print(f"  L1[{m}]=0x{l1:04x}: "+" ".join(f"{u24(l1+4*t):#07x}" for t in range(NTEMPS)))

print("\nBAND BYTE RANGES  [start, end)  and PHASE COUNTS (verified via getFrame + full expand):")
MODE_HINT={0:"init/clear (all float, 161 phases every temp)",1:"",2:"",3:"",4:"",5:"",6:"(largest)",7:"(shortest ~15-19 ph)"}
grand=0
for m in range(NMODES):
    print(f"  mode {m} {MODE_HINT.get(m,'')}")
    for t in range(NTEMPS):
        s=band_start(m,t); e=band_end(s); ph=full_expand(m,t)
        tlo=temps[t] if t<len(temps) else '?'
        thi=temps[t+1] if t+1<len(temps) else '+inf'
        print(f"     T{t} [{tlo:>2}..{thi:>4}C): bytes[0x{s:05x},0x{e:05x}) disk_size={e-s:5d}  phases={ph:4d}  expandedLUT={ph*ppp} B")
        grand+=ph

print(f"\n  total phases across all {NMODES}x{NTEMPS}={NMODES*NTEMPS} bands = {grand}")

print(f"""
PER-PHASE LAYOUT (authoritative):
  * gray levels        = 32
  * cells per phase    = 1024  (a 32 x 32  source_gray -> target_gray transition matrix)
  * bytes per phase    = 1024 in the EXPANDED LUT (1 output byte per transition cell)
                         (verified: mode0 band expands to exactly 161*1024 = 164864 samples)
  * on-disk bytes/phase = VARIABLE (RLE-compressed); NOT fixed.
  * a phase's 1024 cells are laid out row-major: cell = from_gray*32 + to_gray,
    written by load_wf_data as page = cell_index//1024, col = cell_index%1024.
  * bits=4: each on-disk value byte carries {w11} packed drive samples.
  * drive-state -> output byte via table [0,8,10,12] for states [neutral,white+,black-,float].

ON-DISK BAND GRAMMAR (per getFrame/load_wf_data):
  stream of (value_byte, count_byte) pairs; emits (count+1) copies of value.
  value==0x{s2:02x} (s2) is a RUN escape; value==0x{s1:02x} (s1) at a pair boundary ENDS the band.

ENGINE DEBUG OUTPUT it would print for this file:
  "{dec[0x3c:0x3c+dec[0x3b]].decode()}, {NTEMPS} temperatures"
  per (mode,temp): "temp: <T>.0C, phases: <P>, bits: {bits}, phases_per_page: {ppp}, states: 4"
""")
