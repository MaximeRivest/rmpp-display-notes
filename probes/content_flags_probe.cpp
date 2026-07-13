// content_flags_probe.cpp — follow-up to region_sync_probe (2026-07-13):
//
//   * EPContentType sweep: 0 (mono), 1 (grayscale), 2 (color?) — the map dump
//     showed three content categories; quill's QUILL_CONTENT_COLOR=1 actually
//     lands in "grayscale". Same color-bar pixels each time, mode 4 (Content).
//   * EPFramebuffer::UpdateFlag bit sweep: bit0=CompleteRefresh is known;
//     bits 1..4 are unmapped. Small mono Pen-mode rect per flag; a sync jump
//     to ~1s reveals full-panel promotion, odd swap-call times reveal
//     blocking semantics.
//   * temperature() before and after drive activity (returned 0 cold).
//
// Run with EPRENDERER_DUMP_BUFFERS=<dir> to also capture upd-NNNNN.dat frames.

#include "quill.h"

#include <QRect>

#include <dlfcn.h>

#include <cstdint>
#include <cstdio>
#include <ctime>

namespace {

int W = 0, H = 0, STRIDE = 0;
unsigned char *FB = nullptr;
void *instance_ptr = nullptr;

using RectSwap = unsigned long (*)(void *, QRect, int, int, int);
using MemberVoid = void (*)(void *);
using MemberInt = int (*)(const void *);
RectSwap fn_swap = nullptr;
MemberVoid fn_sync = nullptr;
MemberInt fn_temp = nullptr;

int64_t now_us() {
    timespec ts{};
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return int64_t(ts.tv_sec) * 1000000 + ts.tv_nsec / 1000;
}

void fill_rect(int x, int y, int w, int h, uint32_t argb) {
    for (int row = y; row < y + h; ++row) {
        uint32_t *line = reinterpret_cast<uint32_t *>(FB + int64_t(row) * STRIDE);
        for (int col = x; col < x + w; ++col) line[col] = argb;
    }
}

void fill_bars(int x, int y, int w, int h) {
    const uint32_t bars[6] = {0xFFFF0000u, 0xFF00FF00u, 0xFF0000FFu,
                              0xFF00FFFFu, 0xFFFF00FFu, 0xFF000000u};
    int bw = w / 6;
    for (int i = 0; i < 6; ++i) fill_rect(x + i * bw, y, bw, h, bars[i]);
}

void fill_checker(int x, int y, int w, int h, int cell, int phase) {
    for (int row = y; row < y + h; ++row) {
        uint32_t *line = reinterpret_cast<uint32_t *>(FB + int64_t(row) * STRIDE);
        for (int col = x; col < x + w; ++col) {
            bool on = (((row / cell) + (col / cell) + phase) & 1) != 0;
            line[col] = on ? 0xFF000000u : 0xFFFFFFFFu;
        }
    }
}

void swap_report(const char *label, QRect r, int content, int mode, int flags) {
    int64_t t0 = now_us();
    unsigned long tok = fn_swap(instance_ptr, r, content, mode, flags);
    int64_t t1 = now_us();
    quill_process_events();
    if (fn_sync) fn_sync(instance_ptr);
    int64_t t2 = now_us();
    printf("  %-36s token=%-4lu swap=%6lld us  sync=%8lld us\n", label, tok,
           (long long)(t1 - t0), (long long)(t2 - t1));
    fflush(stdout);
}

} // namespace

int main() {
    setvbuf(stdout, nullptr, _IOLBF, 0);

    printf("== init ==\n");
    if (quill_init() != 0) {
        printf("FATAL: quill_init failed\n");
        return 1;
    }
    W = quill_width();
    H = quill_height();
    STRIDE = quill_stride();
    FB = quill_buffer();

    auto instance = reinterpret_cast<void *(*)()>(
        dlsym(RTLD_DEFAULT, "_ZN13EPFramebuffer8instanceEv"));
    instance_ptr = instance ? instance() : nullptr;
    fn_swap = reinterpret_cast<RectSwap>(dlsym(
        RTLD_DEFAULT,
        "_ZN13EPFramebuffer11swapBuffersE5QRect13EPContentType12EPScreenMode6QFlagsINS_10UpdateFlagEE"));
    fn_sync = reinterpret_cast<MemberVoid>(
        dlsym(RTLD_DEFAULT, "_ZN19EPFramebufferSwtcon4syncEv"));
    fn_temp = reinterpret_cast<MemberInt>(
        dlsym(RTLD_DEFAULT, "_ZNK19EPFramebufferSwtcon11temperatureEv"));
    if (!instance_ptr || !fn_swap) {
        printf("FATAL: instance=%p swap=%p\n", instance_ptr, (void *)fn_swap);
        return 1;
    }
    if (fn_temp) printf("  temperature (cold): %d\n", fn_temp(instance_ptr));

    printf("== baseline full white ==\n");
    fill_rect(0, 0, W, H, 0xFFFFFFFFu);
    swap_report("full white (content0 mode3 full)", QRect(0, 0, W, H), 0, 3, 1);

    printf("== content-type sweep, identical color bars, mode4 ==\n");
    // Distinct spots so all three stay on glass together for eyeballing.
    struct {
        int content;
        int x, y;
        const char *label;
    } ct[] = {
        {0, 100, 200, "content0 (mono)"},
        {1, 100, 700, "content1 (grayscale = quill COLOR)"},
        {2, 100, 1200, "content2 (color?)"},
    };
    for (auto &t : ct) {
        fill_bars(t.x, t.y, 600, 300);
        swap_report(t.label, QRect(t.x, t.y, 600, 300), t.content, 4, 0);
    }

    printf("== UpdateFlag sweep, 200x200 mono Pen rect ==\n");
    int phase = 0;
    for (int flag : {0, 2, 4, 8, 16, 1}) { // known full-flash bit0 last
        fill_checker(1100, 200, 200, 200, 25, phase++);
        char label[40];
        snprintf(label, sizeof label, "flags=0x%02x content0 mode0", flag);
        swap_report(label, QRect(1100, 200, 200, 200), 0, 0, flag);
    }

    if (fn_temp) printf("  temperature (after drive): %d\n", fn_temp(instance_ptr));

    printf("== hold for eyeballing (12s): bars = mono/gray/color top-to-bottom ==\n");
    fflush(stdout);
    struct timespec pause = {12, 0};
    nanosleep(&pause, nullptr);

    printf("== restore full white ==\n");
    fill_rect(0, 0, W, H, 0xFFFFFFFFu);
    swap_report("final full white", QRect(0, 0, W, H), 0, 3, 1);

    printf("PROBE COMPLETE\n");
    return 0;
}
