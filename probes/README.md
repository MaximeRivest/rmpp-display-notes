# On-device probes

Small aarch64 programs that observe reMarkable's `libqsgepaper.so` engine on a
Paper Pro you own. They were used to establish the findings in
`../DISPLAY-STACK.md`. Run under a takeover harness (xochitl stopped, kernel
wakelock held) — see the takeover notes in DISPLAY-STACK.md §6.

## Dependencies (you supply these — nothing proprietary is redistributed here)

- **reMarkable developer SDK** (`~/rm-sdk-3.26`): cross-compiler + Qt 6 headers.
- **`libqsgepaper.so`**: pull your own from your device
  (`/usr/lib/plugins/scenegraph/libqsgepaper.so`).
- **A `quill`-style C ABI shim** (`quill_init`/`quill_buffer`/`quill_swap_ex`/…):
  most probes drive the panel through that small C ABI (they `#include
  "quill.h"`). Provide any compatible `libquill.so` + `quill.h`; these probes do
  not ship one. A few probes (`decompress_oracle`) only `dlopen` the vendor lib
  and need no shim.

## What each probe establishes

| probe | what it shows |
|-------|---------------|
| `region_sync_probe.cpp` | per-EPScreenMode `sync()` timings; concurrent-region drive; the QRegion+EPScreenModeMap swap. **Foundational measurement.** |
| `content_flags_probe.cpp` | EPContentType (mono/gray/color) + UpdateFlag bit sweep |
| `waveform_struct_probe.cpp` | dumps the (dead-in-takeover) `get_waveform_data` table — how we learned there are two parse paths |
| `getframe_probe.cpp` | calls exported `getFrame` post-init (returns 0 → global unpopulated in takeover) |
| `init_fault_probe.cpp` | `quill_init` with a SIGSEGV backtrace handler; **located the truncation crash at `load_wf_data+0x2a4`** |
| `decompress_oracle.cpp` | calls vendor `Decompress` via `dlopen`; the fault address it produced revealed the XOR + 16-byte container header |
| `wf_quality_probe.cpp` | gray-ramp + ghost-test pattern for A/B photos |
| `film_probe.cpp` / `fliploop_probe.cpp` | filming rigs (isolated flips / free-running loop) |
| `userwf_trigger_probe.cpp` | tested whether `EPFB_NO_AUTO_WF` forces a user waveform (it doesn't) |

## Build

Adapt the pattern (from the original session's `build.sh`):

```sh
unset LD_LIBRARY_PATH && source ~/rm-sdk-3.26/environment-setup-*
QTINC="$SDKTARGETSYSROOT/usr/include"
$CXX -O2 -std=c++17 -I "$QTINC" -I "$QTINC/QtCore" -I "$QTINC/QtGui" -I /path/to/quill-abi \
    region_sync_probe.cpp \
    -L /path/to/libquill -lquill -L /path/to/vendor -lqsgepaper \
    -lQt6Gui -lQt6Core -ldl -Wl,-rpath,/home/root/quill -o region_sync_probe
# decompress_oracle needs no shim: $CXX -O2 -std=c++17 decompress_oracle.cpp -ldl -o decompress_oracle
# init_fault_probe wants a backtrace: add -g -rdynamic
```
