// film_probe.cpp — repeated full-panel Content refreshes for slow-mo filming
// (2026-07-13). Whichever waveform table is bound when this runs, it drives N
// identical black<->white full-panel flips through the Content full-refresh path
// (quill_swap_ex mode=4 full=1 content=1 -> waveform mode 6), the longest drive.
//
// Each flip is a clean, maximal-contrast transition — the easiest thing to time
// frame-by-frame on a 120/240fps phone camera. A large on-screen band shows the
// cycle number so consecutive flips are distinguishable in the footage. Between
// flips it waits QUILL_FILM_GAP ms (default 2500) so each transition is isolated.
//
// The probe also prints each flip's swap()->sync() wall time (sync = the vendor
// EPFramebufferSwtcon::sync() drain), for the record — but the AUTHORITATIVE
// measurement is the film: count camera frames from first pixel motion to
// settled image.
//
// Env:
//   QUILL_FILM_CYCLES=<n>   number of black<->white flips (default 6)
//   QUILL_FILM_GAP=<ms>     quiet gap between flips (default 2500)
//   QUILL_FILM_LABEL=<str>  short text drawn each frame (e.g. "STOCK"/"FAST")

#include "quill.h"

#include <QRect>

#include <dlfcn.h>

#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <ctime>

namespace {
int W, H, S;
unsigned char *FB;

void *inst = nullptr;
using MemberVoid = void (*)(void *);
MemberVoid fn_sync = nullptr;

int64_t now_us() {
    timespec ts{};
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return int64_t(ts.tv_sec) * 1000000 + ts.tv_nsec / 1000;
}
void sleep_ms(int ms) {
    timespec t = {ms / 1000, (long)(ms % 1000) * 1000000};
    nanosleep(&t, nullptr);
}
uint32_t gray(int v) {
    return 0xFF000000u | (uint32_t(v) << 16) | (uint32_t(v) << 8) | uint32_t(v);
}
void fill(int x, int y, int w, int h, uint32_t c) {
    for (int j = y; j < y + h; ++j) {
        uint32_t *line = reinterpret_cast<uint32_t *>(FB + (size_t)j * S);
        for (int i = x; i < x + w; ++i) line[i] = c;
    }
}

// Draw a big block-digit (0-9) so the cycle index is legible in slow-mo. Simple
// 5x7 block font scaled up; enough to read on camera.
const uint8_t FONT[10][7] = {
    {0x1E,0x33,0x37,0x3B,0x33,0x33,0x1E}, {0x0C,0x1C,0x0C,0x0C,0x0C,0x0C,0x3F},
    {0x1E,0x33,0x30,0x1C,0x06,0x33,0x3F}, {0x1E,0x33,0x30,0x1C,0x30,0x33,0x1E},
    {0x38,0x3C,0x36,0x33,0x7F,0x30,0x78}, {0x3F,0x03,0x1F,0x30,0x30,0x33,0x1E},
    {0x1C,0x06,0x03,0x1F,0x33,0x33,0x1E}, {0x3F,0x33,0x30,0x18,0x0C,0x0C,0x0C},
    {0x1E,0x33,0x33,0x1E,0x33,0x33,0x1E}, {0x1E,0x33,0x33,0x3E,0x30,0x18,0x0E},
};
void draw_digit(int d, int x, int y, int scale, uint32_t c) {
    if (d < 0 || d > 9) return;
    for (int row = 0; row < 7; ++row)
        for (int col = 0; col < 6; ++col)
            if (FONT[d][row] & (1 << col))
                fill(x + col * scale, y + row * scale, scale, scale, c);
}
} // namespace

int main() {
    setvbuf(stdout, nullptr, _IOLBF, 0);
    if (quill_init() != 0) { printf("FATAL init\n"); return 1; }
    W = quill_width(); H = quill_height(); S = quill_stride(); FB = quill_buffer();

    auto instance = reinterpret_cast<void *(*)()>(
        dlsym(RTLD_DEFAULT, "_ZN13EPFramebuffer8instanceEv"));
    inst = instance ? instance() : nullptr;
    fn_sync = reinterpret_cast<MemberVoid>(
        dlsym(RTLD_DEFAULT, "_ZN19EPFramebufferSwtcon4syncEv"));

    int cycles = getenv("QUILL_FILM_CYCLES") ? atoi(getenv("QUILL_FILM_CYCLES")) : 6;
    int gap = getenv("QUILL_FILM_GAP") ? atoi(getenv("QUILL_FILM_GAP")) : 2500;
    const char *label = getenv("QUILL_FILM_LABEL");
    if (!label) label = "?";
    printf("== film_probe: %d flips, %dms gap, label=%s ==\n", cycles, gap, label);
    printf("   (drives Content full-refresh = waveform mode 6, the longest drive)\n");

    // Clean white start.
    fill(0, 0, W, H, gray(255));
    quill_swap_ex(0, 0, W, H, 4, 1, 1);
    quill_process_events();
    if (fn_sync) fn_sync(inst);
    sleep_ms(gap);

    for (int i = 0; i < cycles; ++i) {
        bool black = (i % 2) == 0;
        uint32_t bg = black ? gray(0) : gray(255);
        uint32_t fg = black ? gray(255) : gray(0);
        fill(0, 0, W, H, bg);
        // big cycle digit centered, plus a corner marker so orientation is clear
        draw_digit(i, W / 2 - 60, H / 2 - 120, 20, fg);
        fill(60, 60, 160, 160, fg);   // corner block: high-contrast timing target

        int64_t t0 = now_us();
        quill_swap_ex(0, 0, W, H, 4, 1, 1);   // Content full refresh -> wf mode 6
        int64_t t1 = now_us();
        quill_process_events();
        if (fn_sync) fn_sync(inst);
        int64_t t2 = now_us();
        printf("  flip %d (%s): swap=%lld us  sync=%lld us  [FILM THIS]\n", i,
               black ? "->BLACK" : "->WHITE", (long long)(t1 - t0),
               (long long)(t2 - t1));
        sleep_ms(gap);
    }

    // Restore white.
    fill(0, 0, W, H, gray(255));
    quill_swap_ex(0, 0, W, H, 4, 1, 1);
    quill_process_events();
    if (fn_sync) fn_sync(inst);
    printf("PROBE COMPLETE\n");
    return 0;
}
