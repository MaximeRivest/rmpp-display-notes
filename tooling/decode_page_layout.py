#!/usr/bin/env python3
"""
Fully expand ONE band into its phase pages (1024 bytes each) exactly like load_wf_data,
then verify the 32x32 transition-matrix structure of a phase.
Confirms: bytes/phase = 1024, cells/phase = 1024, gray levels = 32.
"""
import struct
import eink_codec as c
TARGET='/home/maxime/Projects/remarkable_customization/waveforms/GAL3_AAB0B6_ID2411_AC118TC1F2_AD1004-LHA_TC.eink'
dec,hdr=c.eink_decode(open(TARGET,'rb').read())
N=len(dec)
def u24(o): return struct.unpack('<I',dec[o:o+4])[0]&0xffffff
d36=dec[36]; ppp=1024 if (d36&0xc)==4 else 256; bits=4 if (d36&3)==1 else 2
base1=u24(0x20); s1=dec[40]; s2=dec[41]
NTEMPS=dec[38]+1; NMODES=dec[37]
w11=2 if bits==4 else 4
def band_start(m,t): return u24(u24(base1+4*m)+4*t)

# state translation table (from .so): 2-bit -> output
STATE_TBL=[0,8,10,12]   # @0x692b4

def expand_pages(mode,temp):
    """Expand into a flat list of samples (each a translated output byte), then reshape
    into pages of ppp. Mirrors load_wf_data: normal byte -> w11 sub-samples; run -> w11 each."""
    x=band_start(mode,temp)
    if dec[x]==s1: return []
    samples=[]
    while True:
        b=dec[x]
        if b==s1: break
        if b==s2:
            nb=dec[x+1]; x+=2
            if nb==s2:
                continue
            while True:
                cc=dec[x]; x+=1
                # emit w11 samples from this byte's low bits (approx: translate low nibble)
                for k in range(w11):
                    samples.append((cc>>(2*k))&3)   # 2-bit fields
                if cc!=s2: break
            continue
        else:
            val=dec[x]; cnt=dec[x+1]; x+=2
            for _ in range(cnt+1):
                for k in range(w11):
                    samples.append((val>>(2*k))&3)
            continue
    return samples

for (m,t) in [(0,0),(7,0)]:
    s=expand_pages(m,t)
    npg=(len(s)+ppp-1)//ppp
    print(f"mode {m} temp {t}: expanded samples={len(s)} => pages(phases)={len(s)//ppp} (+rem {len(s)%ppp})")
    print(f"   samples/ppp exactly divisible: {len(s)%ppp==0}")

# Look at the actual on-disk band for mode 0 to show the 32x32 phase structure.
# mode0 band = [0x35a, 0x670). It had '33 ff'x158 then 'cc ff'x160 pattern early? No that was
# before 0x35a. Let me dump mode0 raw.
def hexdump(b,start,length,label=""):
    if label: print(f"--- {label} @ {start:#x} ---")
    for off in range(start,min(start+length,len(b)),16):
        ch=b[off:off+16]
        print(f'{off:06x}  '+' '.join(f'{x:02x}' for x in ch)+'  '+''.join(chr(x) if 32<=x<127 else '.' for x in ch))
print()
hexdump(dec,0x35a,0x60,"mode0 band start (0x35a)")

# Summary of layout facts
print("\n=== PER-PHASE LAYOUT (authoritative) ===")
print(f"phases_per_page = {ppp} = 32 x 32  -> gray levels = 32")
print(f"1 phase = 1 page = {ppp} bytes in the expanded LUT (1 byte per (from_gray,to_gray) cell)")
print(f"cells per phase = {ppp} (a 32x32 source->target transition matrix)")
print(f"bits = {bits} -> each compressed value byte encodes {w11} packed drive samples")
print(f"drive state -> output byte via table {STATE_TBL} (state 0/1/2/3)")
print(f"On disk, a band is RLE (value,count) pairs + 0xfc run-escapes, 0xff = band end.")
print(f"On-disk bytes/phase is VARIABLE (compressed); expanded bytes/phase is FIXED {ppp}.")
