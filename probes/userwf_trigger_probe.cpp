// userwf_trigger_probe.cpp — determine how the SWTCON selects a "user defined
// waveform file" instead of auto-selecting by panel serial (2026-07-13).
//
// FINDINGS THIS TESTS (from libqsgepaper.so static analysis):
//   * EPFB_NO_AUTO_WF is checked via qEnvironmentVariableIsSet (@0x35e74):
//     Qt "is set" semantics — presence of the var, any value, disables
//     wf_search auto-selection.
//   * With auto off, the loader prints one of:
//       "Using user defined waveform file."      (puts,  @0x3d18c)
//       "Loading waveforms from: %s\n"           (printf,@0x3d19c)
//     and on failure: "failed to load waveforms from: %s".
//   * Auto path is /usr/share/remarkable/GAL3_<lot>_<tft>_..._TC.eink.
//
// This binary does NOT modify any file. It only sets/clears the env var BEFORE
// quill_init (which triggers EPFramebufferSwtcon construction + waveform load)
// and lets the vendor's own stderr/stdout reveal which path it took. Compare
// two runs (auto vs no-auto) from the wrapper script.
//
// Because the vendor singleton loads the waveform exactly once at construction,
// the env var must be set before the first quill_init in this process — which
// it is, since main() sets it first thing.

#include "quill.h"

#include <cstdio>
#include <cstdlib>
#include <cstring>

int main(int argc, char **argv) {
    setvbuf(stdout, nullptr, _IOLBF, 0);

    // Mode is chosen by the wrapper via QUILL_WF_MODE:
    //   "auto"    - leave env untouched (baseline; should auto-select by serial)
    //   "noauto"  - set EPFB_NO_AUTO_WF=1 (force user-defined path)
    const char *mode = getenv("QUILL_WF_MODE");
    if (!mode) mode = "auto";

    printf("== userwf trigger probe: mode=%s ==\n", mode);

    if (strcmp(mode, "noauto") == 0) {
        setenv("EPFB_NO_AUTO_WF", "1", 1);
        printf("  set EPFB_NO_AUTO_WF=1\n");
    } else {
        unsetenv("EPFB_NO_AUTO_WF");
        printf("  EPFB_NO_AUTO_WF unset (auto-select expected)\n");
    }
    // Report whatever the wrapper injected, for the record.
    printf("  env EPFB_NO_AUTO_WF=%s\n", getenv("EPFB_NO_AUTO_WF")
                                             ? getenv("EPFB_NO_AUTO_WF")
                                             : "(unset)");
    printf("  --- vendor waveform load messages follow ---\n");
    fflush(stdout);

    int rc = quill_init();
    printf("  --- quill_init returned %d ---\n", rc);
    if (rc != 0) {
        // A load failure here (with noauto) tells us the loader looked for a
        // user file and did not find it — the message above names the path.
        printf("  init failed: this is expected if noauto looks for a missing "
               "user file; the path it tried is in the messages above\n");
        printf("PROBE COMPLETE\n");
        return 0;
    }

    // Success: touch the panel once so we can visually confirm the waveform
    // actually drives (a broken user waveform would garble or no-op).
    unsigned char *fb = quill_buffer();
    int W = quill_width(), H = quill_height(), S = quill_stride();
    for (int y = 0; y < H; ++y)
        memset(fb + (size_t)y * S, 0xFF, (size_t)W * 4);
    quill_swap_ex(0, 0, W, H, 3, 1, 0);
    quill_process_events();
    printf("  drove one full-panel white refresh OK\n");
    printf("PROBE COMPLETE\n");
    (void)argc; (void)argv;
    return 0;
}
