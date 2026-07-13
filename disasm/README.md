# Disassembly snapshots

Key functions from `../../quill/vendor/libqsgepaper.so` (ferrari, OS 3.27),
extracted with the ferrari SDK cross-`objdump`. Regenerate with:

    unset LD_LIBRARY_PATH && source ~/rm-sdk-3.26/environment-setup-* && \
    $OBJDUMP -d --start-address=0xSTART --stop-address=0xEND \
      ../../quill/vendor/libqsgepaper.so | grep -v Warning

| file | function | addr | what it establishes |
|------|----------|------|---------------------|
| `Decompress.asm` | `Decompress` | 0x5c4f0 | the custom LZ codec (4-byte groups, dist/count/literal); decoded in `../eink_codec.py` |
| `load_wf_data.asm` | `load_wf_data` | 0x5bbf8 | the LIVE waveform parse+expand into per-(mode,temp) page arrays; crash site `+0x2a4` for bad truncation |
| `getFrame.asm` | `getFrame` | 0x5ba08 | phase-count per (mode,temp); ported in `../decode_phases.py` and `../wf_transform.py` |
| `swapBuffers_impl_updates.asm` | `EPFramebufferAcep2::swapBuffers_impl` | 0x35760+ | the `EPScreenMode → hardcoded waveform mode` mapping (w3 = 2,5,6,7); §5 of DISPLAY-STACK.md |

See `../../quill/docs/DISPLAY-STACK.md` for the full narrative.
