import sys, eink_codec as c, struct
sys.path.insert(0,'/home/maxime/Projects/remarkable_customization/waveforms')
import wf_transform as T

infile='/home/maxime/Projects/remarkable_customization/waveforms/GAL3_AAB0B6_ID2411_AC118TC1F2_AD1004-LHA_TC.eink'
outfile=sys.argv[1]
mode=int(sys.argv[2])
frac=float(sys.argv[3])   # keep this fraction of phases

fd=open(infile,'rb').read()
# iterate: each transform works on file bytes and returns new decompressed; we
# re-encode between steps is expensive (36s each). Instead apply all band edits
# to ONE decompressed buffer, then encode once.
raw,hdr=c.eink_decode(fd)
dec=bytearray(raw)
def u24(o): return struct.unpack('<I',dec[o:o+4])[0]&0xffffff
d36=dec[36]; ppp=1024 if(d36&0xc)==4 else 256; bits=4 if(d36&0x3)==1 else 2
s1=dec[40];s2=dec[41]; base1=u24(0x20); ntemps=dec[38]+1

# Apply truncation to each temp of `mode`, from HIGHEST temp to LOWEST so that
# earlier (lower-address) edits don't invalidate not-yet-processed offsets...
# Actually bands are ordered by (mode,temp) ascending in address. Editing a band
# shifts everything after it. Process from LAST band backward so each edit only
# affects bytes after already-processed bands (which we won't touch again).
# Build list of (temp, band_start_offset_slot) then process high-temp first.
edits=[]
for t in range(ntemps):
    l1=u24(base1+4*mode); bs=u24(l1+4*t)
    g,_=T.parse_band(dec,bs,ppp,bits,s1,s2)
    ph=(g[-1][0]+1) if g else 0
    keep=max(1,int(ph*frac))
    if keep<ph: edits.append((t,keep,ph))

# Process each edit by re-deriving from current dec (offsets change each edit).
total_removed=0
for t,keep,orig in sorted(edits, key=lambda e:-e[0]):  # high temp first (higher addr)
    l1=u24(base1+4*mode); bs=u24(l1+4*t)
    g,sent=T.parse_band(dec,bs,ppp,bits,s1,s2)
    bounds,_=T.true_boundaries(dec,bs,s1,s2)   # snap cut to a real group boundary
    cut_after=None
    for pr,bp in g:
        if pr<keep and bp in bounds: cut_after=bp
        elif pr>=keep: break
    if cut_after is None: continue
    old_end=sent+1; removed=old_end-(cut_after+1)
    new=bytearray(dec[:cut_after]); new.append(s1); new+=dec[old_end:]
    # fix offsets
    for m in range(dec[37]):
        o=base1+4*m; v=struct.unpack('<I',new[o:o+4])[0]&0xffffff
        if v>=old_end: 
            hi=new[o+3]; struct.pack_into('<I',new,o,((v-removed)&0xffffff)|(hi<<24))
        l1m=struct.unpack('<I',new[o:o+4])[0]&0xffffff
        for tt in range(ntemps):
            oo=l1m+4*tt; vv=struct.unpack('<I',new[oo:oo+4])[0]&0xffffff
            if vv>=old_end:
                hi=new[oo+3]; struct.pack_into('<I',new,oo,((vv-removed)&0xffffff)|(hi<<24))
    dec=new; total_removed+=removed
    print(f'  mode{mode}/T{t}: {orig}->{keep} phases (-{orig-keep}), removed {removed}B')

struct.pack_into('>I',dec,4,len(dec))
assert len(dec)<0x100000
out=c.eink_encode(bytes(dec),hdr)
rdec,_=c.eink_decode(out)
assert bytes(rdec)==bytes(dec), "roundtrip mismatch"
# verify all bands
for t in range(ntemps):
    l1=struct.unpack('<I',dec[base1+4*mode:base1+4*mode+4])[0]&0xffffff
    bs=struct.unpack('<I',dec[l1+4*t:l1+4*t+4])[0]&0xffffff
    g,_=T.parse_band(bytearray(dec),bs,ppp,bits,s1,s2)
    ph=(g[-1][0]+1) if g else 0
    print(f'  verify mode{mode}/T{t}: {ph} phases')
open(outfile,'wb').write(out)
print(f'WROTE {outfile}: {len(fd)}->{len(out)}B file, decompressed {len(rdec)}B, total removed {total_removed}B')
