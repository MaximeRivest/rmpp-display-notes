// decompress_oracle.cpp — call the VENDOR's real Decompress on the .eink file
// and dump the ground-truth decompressed bytes (2026-07-13).
//
// This ends the guesswork: instead of reverse-engineering Decompress by
// simulation, we invoke it directly (it's an exported C symbol) and write the
// exact output to a file. Comparing that to our Python port's output reveals
// precisely where the port diverges.
//
// Decompress signature (from disasm @0x5c4f0):
//   Decompress(const uint8_t* src, uint32_t src_len, uint8_t* dst, uint32_t* out_len)
// It writes decompressed bytes to dst (caller provides a >=1MiB buffer) and the
// count to *out_len. DecompressBuffMalloc(size) allocates a 1MiB scratch.
//
// No panel touch, no quill_init, no takeover needed — pure data transform. Safe
// to run with xochitl UP.

#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>

#include <dlfcn.h>
#include <csignal>
#include <unistd.h>

static uint8_t *g_dst = nullptr;
static void segv(int, siginfo_t *si, void *) {
    char buf[128];
    long addr = (long)si->si_addr;
    long base = (long)g_dst;
    int len = snprintf(buf, sizeof buf,
                       "SIGSEGV at %p ; dst=%p ; delta=%ld (0x%lx)\n",
                       si->si_addr, (void *)g_dst, addr - base, addr - base);
    write(2, buf, len);
    _exit(42);
}

int main(int argc, char **argv) {
    if (argc < 3) {
        printf("usage: decompress_oracle <in.eink> <out.raw>\n");
        return 2;
    }
    // Load libqsgepaper explicitly (we're not linked against it here).
    void *lib = dlopen("/usr/lib/plugins/scenegraph/libqsgepaper.so",
                       RTLD_NOW | RTLD_GLOBAL);
    if (!lib) {
        printf("dlopen failed: %s\n", dlerror());
        return 1;
    }
    using DecompFn = void (*)(const uint8_t *, uint32_t, uint8_t *, uint32_t *);
    auto Decompress = reinterpret_cast<DecompFn>(dlsym(lib, "Decompress"));
    if (!Decompress) {
        printf("no Decompress symbol: %s\n", dlerror());
        return 1;
    }
    // The vendor's own allocator sets up the scratch buffer exactly how
    // Decompress expects (1 MiB, and possibly a specific base alignment/offset).
    using BuffMallocFn = uint8_t *(*)(uint32_t);
    auto DecompressBuffMalloc =
        reinterpret_cast<BuffMallocFn>(dlsym(lib, "DecompressBuffMalloc"));
    printf("Decompress @ %p  DecompressBuffMalloc @ %p\n", (void *)Decompress,
           (void *)DecompressBuffMalloc);

    FILE *f = fopen(argv[1], "rb");
    if (!f) { printf("open in failed\n"); return 1; }
    fseek(f, 0, SEEK_END);
    long n = ftell(f);
    fseek(f, 0, SEEK_SET);
    uint8_t *src = (uint8_t *)malloc(n);
    if (fread(src, 1, n, f) != (size_t)n) { printf("read failed\n"); return 1; }
    fclose(f);
    printf("input %ld bytes\n", n);

    // KEY INSIGHT from on-device crashes: Decompress addresses the output with a
    // packed cursor whose base is 0x100000. Writes land at dst[0x100000 + k];
    // back-references read dst[0x100000 + k - dist]. Early back-refs (dist up to
    // ~3080 when k is small) read dst[0x100000 - something] — i.e. the 1 MiB
    // region *below* the logical output. So the real buffer must be
    // dst_base with at least 1 MiB of valid (zeroed) memory before the output
    // window. We allocate 1MiB + 2MiB and hand Decompress a pointer such that
    // its internal +0x100000 lands 1 MiB into our allocation.
    // Writes go to dst[k] (overflow-guarded k < 0x100000, i.e. 1 MiB window).
    // Back-references read dst[k - dist], which for early groups is NEGATIVE
    // (reads before dst). So dst needs readable slack BEFORE it. Allocate
    // slack + 1 MiB window and pass dst = alloc + slack.
    size_t prefix = 0x100000;       // 1 MiB readable slack below dst
    size_t window = 0x100000;       // the 1 MiB output window
    uint8_t *base = (uint8_t *)calloc(prefix + window, 1);
    uint8_t *dst = base + prefix;   // negative reads land in the zeroed slack
    g_dst = dst;
    struct sigaction sa{};
    sa.sa_sigaction = segv;
    sa.sa_flags = SA_SIGINFO;
    sigaction(SIGSEGV, &sa, nullptr);
    uint32_t out_len = 0;
    printf("calling Decompress(src=%p, n=%ld, dst=%p [1MiB slack before], &out_len)...\n",
           (void *)src, n, (void *)dst);
    fflush(stdout);
    Decompress(src, (uint32_t)n, dst, &out_len);
    uint8_t *real_out = dst;
    printf("out_len = %u\n", out_len);
    if (out_len == 0 || out_len > window) {
        printf("suspicious out_len; dumping first 4KiB anyway\n");
        out_len = out_len && out_len < window ? out_len : 4096;
    }

    FILE *o = fopen(argv[2], "wb");
    fwrite(real_out, 1, out_len, o);
    fclose(o);
    printf("wrote %u bytes to %s\n", out_len, argv[2]);

    // Quick structure check.
    printf("first 16: ");
    for (int i = 0; i < 16 && i < (int)out_len; ++i) printf("%02x ", real_out[i]);
    printf("\n(out_len-67)%%256 = %u\n", (out_len >= 67) ? (out_len - 67) % 256 : 999);
    return 0;
}
