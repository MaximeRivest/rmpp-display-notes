// init_fault_probe.cpp — quill_init with a SIGSEGV/SIGABRT handler that reports
// the faulting address and (via backtrace) the vendor function that crashed
// (2026-07-13). Run with a truncated candidate bind-mounted to pinpoint why the
// vendor waveform parse crashes on aggressive truncation.

#include "quill.h"

#include <csignal>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <unistd.h>
#include <execinfo.h>
#include <dlfcn.h>

static void handler(int sig, siginfo_t *si, void *) {
    char buf[256];
    int n = snprintf(buf, sizeof buf, "\n*** SIG%d at fault_addr=%p ***\n",
                     sig, sig == SIGSEGV ? si->si_addr : nullptr);
    write(2, buf, n);
    // Backtrace: which libqsgepaper function was executing.
    void *frames[24];
    int k = backtrace(frames, 24);
    for (int i = 0; i < k; ++i) {
        Dl_info info{};
        if (dladdr(frames[i], &info)) {
            const char *fn = info.dli_fname ? info.dli_fname : "?";
            const char *sn = info.dli_sname ? info.dli_sname : "?";
            long off = info.dli_saddr
                           ? (char *)frames[i] - (char *)info.dli_saddr : 0;
            n = snprintf(buf, sizeof buf, "  #%d %p %s + 0x%lx (%s)\n", i,
                         frames[i], sn, off, fn);
        } else {
            n = snprintf(buf, sizeof buf, "  #%d %p ?\n", i, frames[i]);
        }
        write(2, buf, n);
    }
    _exit(77);
}

int main() {
    setvbuf(stdout, nullptr, _IOLBF, 0);
    struct sigaction sa{};
    sa.sa_sigaction = handler;
    sa.sa_flags = SA_SIGINFO;
    sigaction(SIGSEGV, &sa, nullptr);
    sigaction(SIGABRT, &sa, nullptr);

    printf("== init_fault_probe: calling quill_init ==\n");
    int rc = quill_init();
    printf("quill_init returned %d\n", rc);
    if (rc == 0) printf("fb %dx%d — NO CRASH\n", quill_width(), quill_height());
    printf("PROBE COMPLETE\n");
    return 0;
}
