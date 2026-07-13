// wf_quality_probe.cpp — draw a standardized quality test pattern so a modified
// waveform can be judged for CONTRAST and GHOSTING, not just timing (2026-07-13).
//
// A faster waveform that ruins the image is worthless; sync() timing can't see
// that. This probe draws, in Content (mode 4) color and in mode-3 mono:
//   * a 32-step gray ramp (0..255) — reveals contrast range & banding
//   * fine 2px black/white stripes — reveals sharpness & incomplete drive
//   * a "ghost test": paint solid black, flash to white, then draw gray —
//     residual black haze = ghosting from an under-driven / truncated waveform
//   * pure white and pure black patches — the contrast extremes
//
// It holds each stage on-screen for a photographable interval. Run stock first,
// then with a candidate waveform bind-mounted; compare photos.
//
// Args: QUILL_QP_MODE=color|mono (default color), QUILL_QP_HOLD=<seconds> (default 8)

#include "quill.h"

#include <QRect>

#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <ctime>

namespace {
int W, H, S;
unsigned char *FB;

void px(int x, int y, uint32_t argb) {
    if (x < 0 || y < 0 || x >= W || y >= H) return;
    *reinterpret_cast<uint32_t *>(FB + (size_t)y * S + (size_t)x * 4) = argb;
}
uint32_t gray(int v) {
    if (v < 0) v = 0; if (v > 255) v = 255;
    return 0xFF000000u | (uint32_t(v) << 16) | (uint32_t(v) << 8) | uint32_t(v);
}
void fill(int x, int y, int w, int h, uint32_t c) {
    for (int j = y; j < y + h; ++j)
        for (int i = x; i < x + w; ++i) px(i, j, c);
}
void hold(int secs) {
    struct timespec t = {secs, 0};
    nanosleep(&t, nullptr);
}

int MODE = 4, CONTENT = 1; // color default

void refresh_full() {
    quill_swap_ex(0, 0, W, H, MODE, 1, CONTENT);
    quill_process_events();
}
} // namespace

int main() {
    setvbuf(stdout, nullptr, _IOLBF, 0);
    if (quill_init() != 0) { printf("FATAL init\n"); return 1; }
    W = quill_width(); H = quill_height(); S = quill_stride(); FB = quill_buffer();

    const char *m = getenv("QUILL_QP_MODE");
    if (m && strcmp(m, "mono") == 0) { MODE = 3; CONTENT = 0; }
    const char *hs = getenv("QUILL_QP_HOLD");
    int HOLD = hs ? atoi(hs) : 8;
    printf("== quality probe: mode=%s hold=%ds ==\n", MODE == 3 ? "mono" : "color", HOLD);

    // Clean slate.
    fill(0, 0, W, H, gray(255));
    refresh_full();
    hold(1);

    // --- Stage A: gray ramp (32 steps) ---
    printf("stage A: 32-step gray ramp\n");
    int stepH = 900 / 32;
    for (int s = 0; s < 32; ++s)
        fill(100, 100 + s * stepH, 600, stepH, gray(s * 255 / 31));
    // --- fine stripes ---
    printf("  + 2px stripes\n");
    for (int y = 100; y < 1000; ++y)
        for (int x = 800; x < 1400; ++x)
            px(x, y, ((x / 2) & 1) ? gray(0) : gray(255));
    // --- contrast extremes ---
    fill(100, 1100, 300, 300, gray(0));
    fill(500, 1100, 300, 300, gray(255));
    // color bars (only meaningful in color mode)
    const uint32_t bars[6] = {0xFFFF0000u, 0xFF00FF00u, 0xFF0000FFu,
                              0xFF00FFFFu, 0xFFFF00FFu, 0xFFFFFF00u};
    for (int i = 0; i < 6; ++i) fill(900 + i * 100, 1100, 100, 300, bars[i]);
    refresh_full();
    printf("  HELD %ds — photograph now (ramp banding, stripe sharpness, contrast)\n", HOLD);
    hold(HOLD);

    // --- Stage B: ghost test ---
    printf("stage B: ghost test (black -> white -> mid-gray)\n");
    fill(0, 0, W, H, gray(0));   refresh_full(); hold(1);
    fill(0, 0, W, H, gray(255)); refresh_full(); hold(1);
    fill(0, 0, W, H, gray(128)); refresh_full();
    printf("  HELD %ds — photograph now (any dark haze = ghosting from under-drive)\n", HOLD);
    hold(HOLD);

    // Restore.
    fill(0, 0, W, H, gray(255));
    refresh_full();
    printf("PROBE COMPLETE\n");
    return 0;
}
