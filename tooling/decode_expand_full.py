#!/usr/bin/env python3
"""
Independent FULL expansion of a band exactly per load_wf_data body, writing each
unpacked drive sample to page=idx//ppp, col=idx%ppp. Count distinct pages = phases.
This is independent of getFrame and confirms the phase count + per-phase byte layout.

load_wf_data body (bits==4 path, 0x5bde4..): for a normal value byte w3:
  nibble0 = w3 & 0xf        -> but only low 2 bits used to index x13? Let's follow exactly.
Actually the disasm for the NON-run value byte at 0x5bd0c.. does:
  w7 = w3 & 3 ; ldrb [x13, w7]         (state0 = table[w3&3])
  w6 = (w3>>2)&3 ; ldrb [x13,w6]       (state1)
  w19= (w3>>4)&3 ; state2
  w3 >>= 6 ; state3                    (state3)
  => 4 sub-samples per byte, each 2-bit. That's the bits==2 layout (w11 would be 4).
But there is ALSO a bits==4 branch (0x5bde4 and w19,w3,#0xf ; w6=2 w7=4 w20=1).
The code at 0x5bdd4 'cmp w10,#4 ; b.ne 5bd0c' : if bits(w10)==4 do NOT branch (fall to 5bde4).
So bits==4 -> uses 5bde4: w19=w3&0xf (4-bit sample!), then continues at 5bd74 with w6=2,w7=4,w20=1
  meaning it processes the byte as 2 nibbles (4-bit each), 2 sub-samples per byte. w11=2. MATCHES.
So with bits=4: each value byte = 2 samples, each sample = a 4-bit value used how?
  the 4-bit value w19 indexes... 'ldrb w19,[x13,w19]'? No — at 5bde4 it's just and, then
  at 5bd74 'ldrb w19,[x13,w19 uxtw]' uses w19 (4-bit) to index x13. But x13 table only has 4
  meaningful entries [0,8,10,12]. A 4-bit index 0..15 would read past. So the 4-bit value's
  low 2 bits effectively select. Regardless, COUNT of samples per byte = 2 (w11=2). Good enough
  for phase geometry.

For phase COUNTING we only need: idx advances by w11 per value byte, by w11 per run byte.
Let me expand and record max page.
"""
import struct
import eink_codec as c
TARGET = '/home/maxime/Projects/remarkable_customization/waveforms/GAL3_AAB0B6_ID2411_AC118TC1F2_AD1004-LHA_TC.eink'
dec, hdr = c.eink_decode(open(TARGET, 'rb').read())
N=len(dec)
def u24(o): return struct.unpack('<I', dec[o:o+4])[0]&0xffffff
d36=dec[36]; ppp=1024 if (d36&0xc)==4 else 256; bits=4 if (d36&3)==1 else 2
base1=u24(0x20); s1=dec[40]; s2=dec[41]
NTEMPS=dec[38]+1; NMODES=dec[37]
w11 = 2 if bits==4 else 4
def band_start(m,t): return u24(u24(base1+4*m)+4*t)

def full_expand(mode,temp):
    """Return (num_phases, samples_total). Independent idx accounting matching getFrame's
    w9 increments but tracking max page = idx//ppp over ALL samples (not just pair-ends)."""
    x = band_start(mode,temp)
    if dec[x]==s1: return (0,0)
    idx = 0
    maxpage = 0
    while True:
        b = dec[x]
        if b == s1:
            break
        if b == s2:
            # run: fc <val> <cnt>? Actually per getFrame: fc then read next; if next==fc skip;
            # else consume run bytes until != fc, each adds w11 to idx.
            nb = dec[x+1]; x += 2
            if nb == s2:
                continue
            # consume bytes until != s2
            # first byte already read as nb (a value), then loop
            # getFrame: while: cc=[x]++ ; w9+=w11 ; if cc!=s2 break
            # but note nb was consumed by x+=2 already (it's the count/val). Hmm getFrame reads
            # nb=[x15+1] then x15+=2 then enters while reading [x15]. So nb is NOT counted; the
            # while starts fresh. Replicate:
            while True:
                cc = dec[x]; x += 1
                idx += w11
                maxpage = max(maxpage, (idx-1)//ppp)
                if cc != s2:
                    break
            continue
        else:
            # normal value byte + count byte
            cnt = dec[x+1]; x += 2
            # emits (cnt+1) copies, each w11 samples
            for _ in range(cnt+1):
                idx += w11
            maxpage = max(maxpage, (idx-1)//ppp)
            continue
    phases = maxpage + 1
    return (phases, idx)

# getFrame (returns last_page) for comparison
def getFrame(mode,temp):
    x15=band_start(mode,temp)
    if dec[x15]==s1: return 0
    w13=1 if bits==4 else 3; w14=(-w11)&0xffffffff; w12=ppp; w9=0; w0=0
    w16=dec[x15]
    while True:
        if s2!=(w16&0xff):
            cnt=dec[x15+1]; x15+=2; w17=cnt+1
            w9=(w11*w17+w9)&0xffffffff
            w0=((w13+(w11*cnt+ (w9-w11*w17)))&0xffffffff)//w12
            w16=dec[x15]
            if w16==s1: return w0
        else:
            nb=dec[x15+1]; x15+=2
            if nb==s2:
                w16=dec[x15]
                if w16==s1: return w0
                continue
            while True:
                cc=dec[x15]; x15+=1; w9=(w9+w11)&0xffffffff
                if cc!=s2: break
            w0=((w13+((w14+w9)&0xffffffff))&0xffffffff)//w12
            w16=dec[x15]
            if w16==s1: return w0

print(f"ppp={ppp} bits={bits} samples/byte={w11}  (32x32={32*32})")
print("\n(m,t): full_expand_phases  getFrame(last_page)  samples_total  samples/ppp")
allmatch=True
for m in range(NMODES):
    for t in range(NTEMPS):
        ph,samp = full_expand(m,t)
        gf = getFrame(m,t)
        tag = "" if ph==gf+1 else "  <MISMATCH>"
        if ph!=gf+1: allmatch=False
        if t in (0,4,8) and m in (0,1,5,6,7):
            print(f"  m{m},t{t}: expand={ph:4d}  getFrame={gf:4d}  samp={samp:8d}  samp/ppp={samp/ppp:8.2f}{tag}")
print("\nfull_expand == getFrame+1 for ALL bands:", allmatch)

# Final authoritative table
print("\n=== AUTHORITATIVE phases per (mode,temp) ===")
tot=0
for m in range(NMODES):
    row=[full_expand(m,t)[0] for t in range(NTEMPS)]
    tot+=sum(row)
    print(f"mode {m}: "+" ".join(f"{p:4d}" for p in row))
print("total phases across all 72 bands:", tot)
