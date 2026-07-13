#!/usr/bin/env python3
"""
Exact Python port of getFrame @0x5ba08 (computes 'phases: %d' per (mode,temp) band)
and load_wf_data phase expansion, to determine bytes-per-phase & phase counts.
"""
import eink_codec as c
import struct

TARGET = '/home/maxime/Projects/remarkable_customization/waveforms/GAL3_AAB0B6_ID2411_AC118TC1F2_AD1004-LHA_TC.eink'
dec, hdr = c.eink_decode(open(TARGET, 'rb').read())
N = len(dec)
def u24(o): return struct.unpack('<I', dec[o:o+4])[0] & 0xffffff

d36 = dec[36]
ppp  = 1024 if (d36 & 0xc) == 4 else 256      # phases_per_page  [+3900]
bits = 4    if (d36 & 0x3) == 1 else 2        # bits             [+3896]
base1 = u24(0x20)
s1 = dec[40]   # 0xff band-end sentinel
s2 = dec[41]   # 0xfc run/phase sentinel
NMODES = dec[37]
NTEMPS = dec[38] + 1
print(f"phases_per_page={ppp}  bits={bits}  s1(end)={s1:#x}  s2(run)={s2:#x}")

def band_start(mode, temp):
    l1 = u24(base1 + 4*mode)
    return u24(l1 + 4*temp)

def getFrame(mode, temp, verbose=False):
    """Exact port of getFrame @0x5ba08."""
    x15 = band_start(mode, temp)          # cursor into dec
    if dec[x15] == s1:                     # first byte == end sentinel -> 0 phases
        return 0
    # w11 = (bits==4)? 2 : 4
    w11 = 2 if bits == 4 else 4
    # w13 = (bits==4)? 1 : 3   (csinc: eq(bits==4)-> w13=wzr+1=1 ; ne-> w13=3)
    w13 = 1 if bits == 4 else 3
    w14 = (-w11) & 0xffffffff
    w12 = ppp
    w9 = 0
    w0 = 0
    # main loop
    # state machine: 0x5bab0 loop head with w16 = current byte at x15
    w16 = dec[x15]
    while True:
        # 0x5bab0: cmp w10(s2), w16 ; b.ne 5ba88
        if s2 != (w16 & 0xff):
            # 0x5ba88 path: normal value byte
            w16v = dec[x15+1]          # ldrb [x15,#1]  = count byte
            x15 += 2
            w17 = w16v + 1
            # w16 = w11*w16v + w9 ; w9 = w11*w17 + w9
            w16acc = (w11 * w16v + w9) & 0xffffffff
            w9 = (w11 * w17 + w9) & 0xffffffff
            # 0x5ba9c: w16 = w13 + w16acc ; w0 = w16/w12
            w16f = (w13 + w16acc) & 0xffffffff
            w0 = w16f // w12
            # 0x5baa4: w16 = [x15] ; if == s1 -> return w0
            w16 = dec[x15]
            if w16 == s1:
                return w0
            continue
        else:
            # s2 == w16: run of sentinels. 0x5bab8
            w16b = dec[x15+1]
            x15 += 2
            if w16b == s2:  # 0x5bac0 cmp w16,w10 ; b.eq 5baa4
                # go to 0x5baa4
                w16 = dec[x15]
                if w16 == s1:
                    return w0
                continue
            # 0x5bac8: skip run bytes while == s2
            # ldrb w16=[x15]++ ; w9 += w11 ; if w16 != s2 loop
            while True:
                w16c = dec[x15]; x15 += 1
                w9 = (w9 + w11) & 0xffffffff
                if w16c != s2:
                    break
            # 0x5bad8: w16 = w14 + w9 ; goto 0x5ba9c
            w16acc = (w14 + w9) & 0xffffffff
            w16f = (w13 + w16acc) & 0xffffffff
            w0 = w16f // w12
            w16 = dec[x15]
            if w16 == s1:
                return w0
            continue

print("\n=== phases: %d per (mode,temp) [getFrame exact] ===")
grand = 0
for m in range(NMODES):
    ph = [getFrame(m,t) for t in range(NTEMPS)]
    print(f"mode {m}: " + " ".join(f"{p:5d}" for p in ph))
    grand += sum(ph)
print("sum of all phase counts:", grand)

# Debug print line the engine emits: "temp: %.1fC, phases: %d, bits: %d, phases_per_page: %d, states: %d"
temps = list(dec[0x30:0x3a])
print("\n=== engine would print (mode 5 example, per temp) ===")
for t in range(NTEMPS):
    ph = getFrame(5, t)
    tC = temps[t] if t < len(temps) else '?'
    print(f"  temp: {tC}.0C, phases: {ph}, bits: {bits}, phases_per_page: {ppp}, states: 4")
