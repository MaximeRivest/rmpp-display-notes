// fliploop_probe.cpp — free-running full-panel flip loop for slow-mo filming
// (2026-07-13). Drives back-to-back Content full-refreshes (waveform mode 6) for
// a FIXED wall-clock duration, WITHOUT waiting on EPFramebufferSwtcon::sync()
// between flips. The panel then free-runs at whatever rate the loaded waveform
// actually permits: a shorter (truncated) waveform lets the generator finish its
// phases sooner, so more flips land per second — directly visible on camera.
//
// Because both passes (stock and truncated) run for the SAME duration, you just
// count flips per pass in the footage: more flips = faster waveform. No need to
// time a single transition.
//
// We pace the swap() submissions modestly so we don't just queue thousands of
// updates the engine coalesces — one submission, then a small fixed poll wait
// (NOT sync), then the next. The panel's own generator/vsync cadence sets the
// real rate. QUILL_FLIP_SUBMIT_MS controls the submit interval floor.
//
// Env:
//   QUILL_FLIP_SECONDS=<n>     total run seconds per pass (default 15)
//   QUILL_FLIP_SUBMIT_MS=<ms>  min gap between swap submissions (default 60)
//   QUILL_FLIP_LABEL=<str>     label printed (STOCK / FAST)

#include "quill.h"

#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <ctime>

namespace {
int W, H, S;
unsigned char *FB;

int64_t now_us() {
    timespec ts{};
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return int64_t(ts.tv_sec) * 1000000 + ts.tv_nsec / 1000;
}
void sleep_ms(int ms) {
    if (ms <= 0) return;
    timespec t = {ms / 1000, (long)(ms % 1000) * 1000000};
    nanosleep(&t, nullptr);
}
uint32_t gray(int v) {
    return 0xFF000000u | (uint32_t(v) << 16) | (uint32_t(v) << 8) | uint32_t(v);
}
void fill_screen(uint32_t c) {
    for (int j = 0; j < H; ++j) {
        uint32_t *line = reinterpret_cast<uint32_t *>(FB + (size_t)j * S);
        for (int i = 0; i < W; ++i) line[i] = c;
    }
}
} // namespace

int main() {
    setvbuf(stdout, nullptr, _IOLBF, 0);
    if (quill_init() != 0) { printf("FATAL init\n"); return 1; }
    W = quill_width(); H = quill_height(); S = quill_stride(); FB = quill_buffer();

    int seconds = getenv("QUILL_FLIP_SECONDS") ? atoi(getenv("QUILL_FLIP_SECONDS")) : 15;
    int submit_ms = getenv("QUILL_FLIP_SUBMIT_MS") ? atoi(getenv("QUILL_FLIP_SUBMIT_MS")) : 60;
    const char *label = getenv("QUILL_FLIP_LABEL");
    if (!label) label = "?";

    printf("== fliploop: %ds free-run, submit>=%dms, label=%s ==\n", seconds,
           submit_ms, label);
    printf("   back-to-back Content full-refresh (wf mode 6), NO sync() wait.\n");
    printf("   COUNT FLIPS in the footage: more flips = faster waveform.\n");

    // Clean white start (this one we DO sync, to start from a settled panel).
    fill_screen(gray(255));
    quill_swap_ex(0, 0, W, H, 4, 1, 1);
    quill_process_events();
    sleep_ms(1200);

    int64_t start = now_us();
    int64_t deadline = start + (int64_t)seconds * 1000000;
    int flips = 0;
    while (now_us() < deadline) {
        int64_t t = now_us();
        uint32_t bg = (flips % 2 == 0) ? gray(0) : gray(255);
        fill_screen(bg);
        // Content full refresh, free-running (no sync wait).
        quill_swap_ex(0, 0, W, H, 4, 1, 1);
        quill_process_events();
        ++flips;
        // pace submissions to the floor interval, but never wait on sync()
        int64_t elapsed = now_us() - t;
        int wait = submit_ms - (int)(elapsed / 1000);
        sleep_ms(wait);
    }
    int64_t dur = now_us() - start;

    printf("\n== RESULT (%s): %d flips in %.2f s = %.2f flips/sec ==\n", label,
           flips, dur / 1e6, flips * 1e6 / dur);
    printf("   (compare this flips/sec across stock vs truncated passes)\n");

    fill_screen(gray(255));
    quill_swap_ex(0, 0, W, H, 4, 1, 1);
    quill_process_events();
    printf("PROBE COMPLETE\n");
    return 0;
}
