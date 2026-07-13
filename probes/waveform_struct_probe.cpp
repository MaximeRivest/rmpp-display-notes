// waveform_struct_probe.cpp — read-only dump of the parsed waveform cube
// (2026-07-13). Resolves the vendor's per-mode waveform-struct table and prints
// each mode's dimensions and frame count WITHOUT calling get_waveform_data
// (which is a consuming iterator that frees the struct at end-of-playback).
//
// HOW IT FINDS THE TABLE (no exported symbol for the global):
//   get_waveform_data (exported) begins:
//       adrp x20, <page>          ; 0x9?????
//       add  x20, x20, #0xf48     ; x20 = &g_wf_table
//       ldr  x19, [x20, w0, lsl #3]   ; per-mode struct pointer
//   We read those two instructions from the loaded .text at run time and
//   reconstruct the absolute address of g_wf_table. This is robust to ASLR
//   because we decode the actual mapped instructions, not a file offset.
//
// STRUCT LAYOUT (from get_waveform_data @ 0x5c2d0 disassembly):
//   +0  u32 selector      (index into a second offset table)
//   +4  u32 cursor        (next frame to emit; mutated by get_waveform_data)
//   +8  u32 limit         (total frames == length of the playback)
//   +12 u32 dim0          }
//   +16 u32 dim1          } dim0*dim1 = bytes emitted per frame
//   +24 ptr u16_indices   (per-output-cell index into a byte LUT)
//
// dim0*dim1 is the per-frame output size. For a transition-matrix waveform this
// is (gray_levels x gray_levels); for Gallery-3, gray_levels is expected to be
// small (e.g. 8, 16, or 32). limit is the frame count == update duration in
// frames. Together: mode M drives (dim0 x dim1) transitions over `limit` frames.

#include "quill.h"

#include <QRect>

#include <dlfcn.h>

#include <cstdint>
#include <cstdio>
#include <cstring>

namespace {

struct WfStruct {
    uint32_t selector;
    uint32_t cursor;
    uint32_t limit;
    uint32_t dim0;
    uint32_t dim1;
    uint32_t pad;
    uint64_t indices;
};

// Decode `adrp Xd, imm` + `add Xd, Xd, #imm12` starting at `insn` to an
// absolute address. Returns 0 if the pattern doesn't match.
uint64_t decode_adrp_add(const uint32_t *insn) {
    uint32_t i0 = insn[0], i1 = insn[1];
    // ADRP: bits[31]=1 op, bits[28:24]=10000
    if ((i0 & 0x9f000000u) != 0x90000000u) return 0;
    // ADD (immediate, 64-bit): bits[31:22] = 1001000100
    if ((i1 & 0xffc00000u) != 0x91000000u) return 0;
    int64_t immlo = (i0 >> 29) & 0x3;
    int64_t immhi = (i0 >> 5) & 0x7ffff;
    int64_t imm = (immhi << 2 | immlo) << 12; // page offset, sign-extend below
    imm = (imm << 31) >> 31;                  // sign-extend from bit 32
    uint64_t pc_page = reinterpret_cast<uint64_t>(insn) & ~0xfffULL;
    uint64_t page = pc_page + static_cast<uint64_t>(imm);
    uint32_t add_imm = (i1 >> 10) & 0xfff;
    return page + add_imm;
}

const char *mode_name(int m) {
    switch (m) {
    case 0: return "Pen";
    case 1: return "Mono";
    case 2: return "Animation";
    case 3: return "UI";
    case 4: return "Content";
    case 5: return "Sleep";
    default: return "?";
    }
}

} // namespace

int main() {
    setvbuf(stdout, nullptr, _IOLBF, 0);

    printf("== init (loads the waveform for this panel) ==\n");
    if (quill_init() != 0) {
        printf("FATAL: quill_init failed\n");
        return 1;
    }
    // A single benign swap forces the vendor to build LUTs / populate the table
    // for at least the mode used, if lazy.
    unsigned char *fb = quill_buffer();
    int W = quill_width(), H = quill_height(), S = quill_stride();
    for (int y = 0; y < H; ++y)
        memset(fb + (size_t)y * S, 0xFF, (size_t)W * 4);
    quill_swap_ex(0, 0, W, H, 3, 1, 0);
    quill_process_events();

    auto gwd = reinterpret_cast<const uint32_t *>(
        dlsym(RTLD_DEFAULT, "get_waveform_data"));
    if (!gwd) {
        printf("FATAL: get_waveform_data not found\n");
        return 1;
    }
    printf("== locate g_wf_table via get_waveform_data prologue ==\n");
    // First two instructions of get_waveform_data are the adrp/add pair.
    uint64_t table_addr = decode_adrp_add(gwd);
    if (!table_addr) {
        // The pair may not be the very first two insns; scan the first 8.
        for (int i = 0; i < 8 && !table_addr; ++i)
            table_addr = decode_adrp_add(gwd + i);
    }
    if (!table_addr) {
        printf("FATAL: could not decode g_wf_table address\n");
        printf("  first insns: %08x %08x %08x %08x\n", gwd[0], gwd[1], gwd[2],
               gwd[3]);
        return 1;
    }
    auto table = reinterpret_cast<WfStruct **>(table_addr);
    printf("  g_wf_table @ %p\n", (void *)table_addr);

    printf("== per-mode waveform structs (read-only) ==\n");
    printf("%4s %-10s %8s %8s %8s %12s  %s\n", "mode", "name", "cursor",
           "limit", "dim0", "dim1", "per-frame(dim0*dim1)");
    for (int m = 0; m < 16; ++m) {
        WfStruct *s = table[m];
        if (!s) {
            printf("%4d %-10s   <null>\n", m, mode_name(m));
            continue;
        }
        // Defensive: the pointer could be junk for unused slots. Only trust
        // fields if they look sane (limit and dims bounded).
        uint32_t limit = s->limit, d0 = s->dim0, d1 = s->dim1;
        bool sane = limit < 100000 && d0 < 100000 && d1 < 100000 && d0 && d1;
        printf("%4d %-10s %8u %8u %8u %12u  %u%s\n", m, mode_name(m), s->cursor,
               limit, d0, d1, d0 * d1, sane ? "" : "  <suspect>");
    }

    printf("== interpretation ==\n");
    printf("  dim0*dim1 = per-frame output cells. If a transition matrix,\n");
    printf("  sqrt(cells) = gray levels; limit = frame count = update length.\n");

    printf("PROBE COMPLETE\n");
    return 0;
}
