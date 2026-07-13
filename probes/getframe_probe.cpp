// getframe_probe.cpp — after the vendor parses the (bind-mounted) waveform,
// call the exported getFrame(mode,temp) to read the phase count the ENGINE
// computes per band (2026-07-13). This is ground truth for whether a truncated
// table actually reduced the played phase count, independent of our Python port.
//
// getFrame(int mode, int temp) reads the globally-parsed waveform (set up during
// EPFramebuffer construction) and returns last_page (phases-1). We call it for
// every (mode,temp) and print phases = getFrame+1.
//
// Run under takeover with a candidate .eink bind-mounted; compare its output to
// stock to confirm the truncation reached the engine's parse.

#include "quill.h"

#include <dlfcn.h>
#include <cstdio>

int main() {
    setvbuf(stdout, nullptr, _IOLBF, 0);
    // quill_init constructs EPFramebuffer, which loads+parses the waveform into
    // the global getFrame reads.
    if (quill_init() != 0) { printf("FATAL: quill_init failed\n"); return 1; }
    printf("fb %dx%d\n", quill_width(), quill_height());

    using GetFrame = int (*)(int, int);
    auto getFrame = reinterpret_cast<GetFrame>(dlsym(RTLD_DEFAULT, "getFrame"));
    if (!getFrame) {
        printf("FATAL: getFrame not found: %s\n", dlerror());
        return 1;
    }

    printf("== per-band phase counts (getFrame+1), 8 modes x 9 temps ==\n");
    for (int m = 0; m < 8; ++m) {
        printf("mode %d:", m);
        for (int t = 0; t < 9; ++t) {
            int lp = getFrame(m, t);          // last_page = phases - 1
            printf(" %4d", lp + 1);
        }
        printf("\n");
    }
    printf("PROBE COMPLETE\n");
    return 0;
}
