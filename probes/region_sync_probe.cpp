// region_sync_probe.cpp — on-device probe for the unused libqsgepaper surface
// discovered by symbol/typeinfo analysis (2026-07-13):
//
//   EPFramebuffer <- EPFramebufferSwtcon <- EPFramebufferAcep2 (ferrari)
//
//   * backend identity (vtable dladdr)
//   * EPFramebufferSwtcon::sync() — completion wait quill never used
//   * EPFramebufferSwtcon::temperature(), EPFramebufferAcep2::capabilities()
//   * per-mode swap+sync timing (modes 0..5, mono and color content)
//   * no-change swap (does the engine diff pixels?)
//   * one big rect vs 16 disjoint rects (does the engine parallelize regions?)
//   * sustained mono churn (max issue rate, does the pipeline back up?)
//   * EPFramebuffer::swapBuffers(QRegion, EPContentMap, EPScreenModeMap, flags)
//     with different waveform modes per region in a single swap
//
// Every vendor entry point resolves via dlsym; a missing symbol skips its
// stage. The map-object stage constructs vendor C++ objects on oversized
// zeroed storage (sizes unknown) and therefore runs last, after all timing
// data has been printed. Exotic modes 6..9 only run with QUILL_PROBE_SWEEP=1;
// QUILL_PROBE_SKIP_MAPS=1 skips the map stage.

#include "quill.h"

#include <QRect>
#include <QRegion>
#include <QSize>

#include <dlfcn.h>

#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <ctime>

namespace {

int W = 0, H = 0, STRIDE = 0;
unsigned char *FB = nullptr;

int64_t now_us() {
    timespec ts{};
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return int64_t(ts.tv_sec) * 1000000 + ts.tv_nsec / 1000;
}

// Panel buffer is RGB32 little-endian B,G,R,0xFF.
void fill_rect(int x, int y, int w, int h, uint32_t argb) {
    for (int row = y; row < y + h; ++row) {
        uint32_t *line = reinterpret_cast<uint32_t *>(FB + int64_t(row) * STRIDE);
        for (int col = x; col < x + w; ++col) line[col] = argb;
    }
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

void *instance_ptr = nullptr;
using MemberVoid = void (*)(void *);
using MemberInt = int (*)(const void *);
MemberVoid fn_sync = nullptr;

// swap + event pump + sync, all timed. Returns via out-params.
void swap_sync_timed(int x, int y, int w, int h, int mode, int full, int content,
                     unsigned long *token, int64_t *swap_us, int64_t *sync_us) {
    int64_t t0 = now_us();
    *token = quill_swap_ex(x, y, w, h, mode, full, content);
    int64_t t1 = now_us();
    quill_process_events();
    if (fn_sync) fn_sync(instance_ptr);
    int64_t t2 = now_us();
    *swap_us = t1 - t0;
    *sync_us = t2 - t1;
}

void report(const char *label, unsigned long token, int64_t swap_us, int64_t sync_us) {
    printf("  %-34s token=%-6lu swap=%6lld us  sync=%8lld us\n", label, token,
           (long long)swap_us, (long long)sync_us);
    fflush(stdout);
}

} // namespace

int main() {
    setvbuf(stdout, nullptr, _IOLBF, 0);

    printf("== stage 0: init ==\n");
    if (quill_init() != 0) {
        printf("FATAL: quill_init failed\n");
        return 1;
    }
    W = quill_width();
    H = quill_height();
    STRIDE = quill_stride();
    FB = quill_buffer();
    printf("  fb %dx%d stride=%d format=%d\n", W, H, STRIDE, quill_format());

    using Instance = void *(*)();
    auto instance =
        reinterpret_cast<Instance>(dlsym(RTLD_DEFAULT, "_ZN13EPFramebuffer8instanceEv"));
    instance_ptr = instance ? instance() : nullptr;
    if (!instance_ptr) {
        printf("FATAL: no EPFramebuffer instance\n");
        return 1;
    }

    printf("== stage 1: backend identity ==\n");
    bool is_acep2 = false;
    {
        void *vptr = *reinterpret_cast<void **>(instance_ptr);
        Dl_info info{};
        if (dladdr(vptr, &info) && info.dli_sname) {
            printf("  vtable symbol: %s (%s)\n", info.dli_sname,
                   info.dli_fname ? info.dli_fname : "?");
            is_acep2 = strstr(info.dli_sname, "Acep2") != nullptr;
        } else {
            printf("  vtable symbol: unresolved (vptr=%p)\n", vptr);
        }
    }

    printf("== stage 2: swtcon introspection ==\n");
    fn_sync = reinterpret_cast<MemberVoid>(
        dlsym(RTLD_DEFAULT, "_ZN19EPFramebufferSwtcon4syncEv"));
    printf("  sync(): %s\n", fn_sync ? "resolved" : "MISSING");
    if (auto fn_temp = reinterpret_cast<MemberInt>(
            dlsym(RTLD_DEFAULT, "_ZNK19EPFramebufferSwtcon11temperatureEv")))
        printf("  temperature(): %d\n", fn_temp(instance_ptr));
    if (is_acep2) {
        if (auto fn_caps = reinterpret_cast<MemberInt>(
                dlsym(RTLD_DEFAULT, "_ZNK18EPFramebufferAcep212capabilitiesEv")))
            printf("  capabilities(): 0x%x\n", unsigned(fn_caps(instance_ptr)));
    }
    if (auto ui_mode = reinterpret_cast<int *>(
            dlsym(RTLD_DEFAULT, "_ZN15EPScreenModeMap12uiScreenModeE")))
        printf("  EPScreenModeMap::uiScreenMode = %d\n", *ui_mode);

    unsigned long token;
    int64_t swap_us, sync_us;

    printf("== stage 3: baseline full paint (mode 3, full=1) ==\n");
    fill_rect(0, 0, W, H, 0xFFFFFFFFu);
    swap_sync_timed(0, 0, W, H, 3, 1, QUILL_CONTENT_MONO, &token, &swap_us, &sync_us);
    report("full white, mode3 full", token, swap_us, sync_us);

    printf("== stage 4: per-mode swap+sync timing (300x300) ==\n");
    struct ModeTest {
        int mode;
        int content;
        const char *label;
    } tests[] = {
        {0, QUILL_CONTENT_MONO, "mode0 MONO (fastest ink)"},
        {1, QUILL_CONTENT_MONO, "mode1 MONO (fast gray)"},
        {2, QUILL_CONTENT_MONO, "mode2 MONO (unknown)"},
        {3, QUILL_CONTENT_MONO, "mode3 MONO (quality)"},
        {3, QUILL_CONTENT_COLOR, "mode3 COLOR"},
        {4, QUILL_CONTENT_COLOR, "mode4 COLOR (default)"},
        {5, QUILL_CONTENT_COLOR, "mode5 COLOR"},
    };
    int phase = 0;
    for (const ModeTest &t : tests) {
        // Same spot every time; alternate the checker phase so every swap has
        // real pixel changes to drive.
        fill_checker(100, 100, 300, 300, 30, phase++);
        swap_sync_timed(100, 100, 300, 300, t.mode, 0, t.content, &token, &swap_us,
                        &sync_us);
        report(t.label, token, swap_us, sync_us);
    }

    if (getenv("QUILL_PROBE_SWEEP")) {
        printf("== stage 4b: exotic mode sweep 6..9 (60x60) ==\n");
        for (int mode = 6; mode <= 9; ++mode) {
            fill_checker(500, 100, 60, 60, 10, phase++);
            char label[32];
            snprintf(label, sizeof label, "mode%d MONO", mode);
            swap_sync_timed(500, 100, 60, 60, mode, 0, QUILL_CONTENT_MONO, &token,
                            &swap_us, &sync_us);
            report(label, token, swap_us, sync_us);
        }
    }

    printf("== stage 5: no-change swap (diff check) ==\n");
    swap_sync_timed(100, 100, 300, 300, 0, 0, QUILL_CONTENT_MONO, &token, &swap_us,
                    &sync_us);
    report("identical pixels, mode0", token, swap_us, sync_us);

    printf("== stage 6: one 640x640 vs 16x 160x160 (mode0) ==\n");
    fill_checker(200, 600, 640, 640, 40, phase++);
    swap_sync_timed(200, 600, 640, 640, 0, 0, QUILL_CONTENT_MONO, &token, &swap_us,
                    &sync_us);
    report("one 640x640", token, swap_us, sync_us);
    fill_checker(200, 600, 640, 640, 40, phase++);
    {
        int64_t t0 = now_us();
        unsigned long first = 0, last = 0;
        for (int i = 0; i < 16; ++i) {
            int gx = 200 + (i % 4) * 160, gy = 600 + (i / 4) * 160;
            last = quill_swap_ex(gx, gy, 160, 160, 0, 0, QUILL_CONTENT_MONO);
            if (i == 0) first = last;
        }
        int64_t t1 = now_us();
        quill_process_events();
        if (fn_sync) fn_sync(instance_ptr);
        int64_t t2 = now_us();
        printf("  16 rects: tokens %lu..%lu  issue=%lld us  sync=%lld us\n", first,
               last, (long long)(t1 - t0), (long long)(t2 - t1));
    }

    printf("== stage 7: sustained mono churn (120 swaps, 200x200) ==\n");
    {
        int64_t worst = 0, total = 0;
        int64_t t0 = now_us();
        for (int i = 0; i < 120; ++i) {
            fill_checker(1000, 600, 200, 200, 25, i);
            int64_t s0 = now_us();
            quill_swap_ex(1000, 600, 200, 200, 0, 0, QUILL_CONTENT_MONO);
            quill_process_events();
            int64_t d = now_us() - s0;
            total += d;
            if (d > worst) worst = d;
        }
        int64_t t1 = now_us();
        if (fn_sync) fn_sync(instance_ptr);
        int64_t t2 = now_us();
        printf("  120 swaps in %lld ms -> %.1f swaps/s issue rate\n",
               (long long)((t1 - t0) / 1000), 120.0 * 1e6 / double(t1 - t0));
        printf("  per-swap call: avg=%lld us worst=%lld us; drain sync=%lld us\n",
               (long long)(total / 120), (long long)worst, (long long)(t2 - t1));
    }

    if (!getenv("QUILL_PROBE_SKIP_MAPS")) {
        printf("== stage 8: QRegion + content/mode map swapBuffers ==\n");
        using CMapCtor = void (*)(void *, QSize);
        using MMapCtor = void (*)(void *, QSize, void *);
        using SetType = void (*)(void *, QRect, int);
        using SetMode = void (*)(void *, const QRegion &, int);
        using DumpFn = void (*)(const void *);
        using IsOnly = bool (*)(const void *, int);
        using RegionSwap = unsigned long (*)(void *, const QRegion &, const void *,
                                             const void *, int);

        auto cmap_ctor = reinterpret_cast<CMapCtor>(
            dlsym(RTLD_DEFAULT, "_ZN12EPContentMapC1E5QSize"));
        auto mmap_ctor = reinterpret_cast<MMapCtor>(dlsym(
            RTLD_DEFAULT, "_ZN15EPScreenModeMapC1E5QSizeOSt6vectorINS_11TranslationESaIS2_EE"));
        auto set_type = reinterpret_cast<SetType>(
            dlsym(RTLD_DEFAULT, "_ZN12EPContentMap14setTypeForRectE5QRect13EPContentType"));
        auto set_mode = reinterpret_cast<SetMode>(dlsym(
            RTLD_DEFAULT, "_ZN15EPScreenModeMap16setModeForRegionERK7QRegion12EPScreenMode"));
        auto cmap_dump =
            reinterpret_cast<DumpFn>(dlsym(RTLD_DEFAULT, "_ZNK12EPContentMap4dumpEv"));
        auto mmap_dump =
            reinterpret_cast<DumpFn>(dlsym(RTLD_DEFAULT, "_ZNK15EPScreenModeMap4dumpEv"));
        auto is_only = reinterpret_cast<IsOnly>(
            dlsym(RTLD_DEFAULT, "_ZNK15EPScreenModeMap6isOnlyE12EPScreenMode"));
        auto region_swap = reinterpret_cast<RegionSwap>(dlsym(
            RTLD_DEFAULT,
            "_ZN13EPFramebuffer11swapBuffersERK7QRegionRK12EPContentMapRK15EPScreenModeMap6QFlagsINS_10UpdateFlagEE"));

        if (!cmap_ctor || !mmap_ctor || !set_type || !set_mode || !region_swap) {
            printf("  MISSING symbols: cmap_ctor=%p mmap_ctor=%p set_type=%p "
                   "set_mode=%p region_swap=%p — skipping\n",
                   (void *)cmap_ctor, (void *)mmap_ctor, (void *)set_type,
                   (void *)set_mode, (void *)region_swap);
        } else {
            // Object sizes are unknown; 512 zeroed bytes is far above any
            // plausible layout (QSize + a few Qt containers). Leaked on exit —
            // no destructors are exported.
            alignas(16) static unsigned char cmap_buf[512] = {};
            alignas(16) static unsigned char mmap_buf[512] = {};
            struct {
                void *a = nullptr, *b = nullptr, *c = nullptr;
            } empty_vec; // moved-from empty std::vector<Translation>

            printf("  constructing EPContentMap(%d,%d)...\n", W, H);
            cmap_ctor(cmap_buf, QSize(W, H));
            printf("  constructing EPScreenModeMap(%d,%d, {})...\n", W, H);
            mmap_ctor(mmap_buf, QSize(W, H), &empty_vec);
            printf("  both constructed\n");

            const QRect rect_a(100, 1300, 400, 400); // fast mono half
            const QRect rect_b(700, 1300, 400, 400); // quality color half
            set_type(cmap_buf, QRect(0, 0, W, H), QUILL_CONTENT_MONO);
            set_type(cmap_buf, rect_b, QUILL_CONTENT_COLOR);
            set_mode(mmap_buf, QRegion(rect_a), 0);
            set_mode(mmap_buf, QRegion(rect_b), 4);
            printf("  maps populated (A=mode0/mono, B=mode4/color)\n");
            if (is_only)
                printf("  isOnly(0)=%d isOnly(4)=%d\n", int(is_only(mmap_buf, 0)),
                       int(is_only(mmap_buf, 4)));
            if (cmap_dump) { printf("  -- EPContentMap::dump --\n"); cmap_dump(cmap_buf); }
            if (mmap_dump) { printf("  -- EPScreenModeMap::dump --\n"); mmap_dump(mmap_buf); }

            fill_checker(rect_a.x(), rect_a.y(), rect_a.width(), rect_a.height(), 25, 0);
            // Color bars in B: red / green / blue / black columns (BGRA order).
            const uint32_t bars[4] = {0xFFFF0000u, 0xFF00FF00u, 0xFF0000FFu, 0xFF000000u};
            for (int i = 0; i < 4; ++i)
                fill_rect(rect_b.x() + i * 100, rect_b.y(), 100, rect_b.height(),
                          bars[i]);

            QRegion region = QRegion(rect_a) + QRegion(rect_b);
            int64_t t0 = now_us();
            unsigned long tok = region_swap(instance_ptr, region, cmap_buf, mmap_buf, 0);
            int64_t t1 = now_us();
            quill_process_events();
            if (fn_sync) fn_sync(instance_ptr);
            int64_t t2 = now_us();
            printf("  region swap: token=%lu swap=%lld us sync=%lld us\n", tok,
                   (long long)(t1 - t0), (long long)(t2 - t1));
            printf("  VISUAL: left square = mono checker (fast), right = 4 color "
                   "bars (quality), one swap call\n");
        }
    }

    printf("== stage 9: restore full white ==\n");
    fill_rect(0, 0, W, H, 0xFFFFFFFFu);
    swap_sync_timed(0, 0, W, H, 3, 1, QUILL_CONTENT_MONO, &token, &swap_us, &sync_us);
    report("final full white", token, swap_us, sync_us);

    printf("PROBE COMPLETE\n");
    return 0;
}
