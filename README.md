# rmpp-display-notes — reMarkable Paper Pro e-paper reverse engineering

Independent reverse-engineering notes and tooling for the reMarkable Paper Pro
(ferrari) color Gallery-3 e-paper display stack: the vendor engine's swap API,
the `EPScreenMode`→waveform-mode mapping, and the `.eink` waveform-table format
(container codec + internal structure), plus experiments in editing waveforms
and where the real latency leverage is.

---

## Provenance — how this was produced (read this first)

**Everything here was derived independently, directly from reMarkable's own
proprietary library `libqsgepaper.so`**, using only:

- `objdump` / `readelf` / `strings` (standard ELF tooling) on `libqsgepaper.so`,
  a copy pulled from a reMarkable Paper Pro **owned by the author**;
- the reMarkable developer-program SDK (Qt 6 headers, cross-compiler);
- black-box on-device probing (small programs that `dlsym`/`dlopen` the vendor
  symbols and observe timing/behavior) on the author's own device.

**What this is NOT derived from:**

- **This is not derived from [`asivery/epfb-re`](https://github.com/asivery/epfb-re).**
  No epfb-re source, headers, or disassembly were consulted while producing any
  of this. asivery independently reverse-engineered the same vendor library and
  published epfb-re (GPLv3); this is a *separate, parallel* reverse engineering
  of the same reMarkable library. Two independent objdump sessions on the same
  proprietary blob arrive at reMarkable's own symbol names — that's convergence
  on facts about reMarkable's code, not derivation from anyone's RE of it.
  Credit to asivery for prior independent work on this library.

- **This is not, and must not be folded into, the `quill` clean-room repo.**
  `quill` is a clean-room MIT reimplementation of a framebuffer adapter, built
  deliberately at the public C-ABI boundary *without* going into these vendor
  internals (see quill's `CLEANROOM.md`). The material here is the opposite —
  below-the-C-ABI investigation of the vendor engine — so it lives in its own
  repo to keep quill's clean-room narrative unambiguous. These findings were
  produced in a separate research effort and did not inform quill's
  implementation.

**What is NOT included (and why):**

- The vendor library `libqsgepaper.so` itself — reMarkable's copyrighted
  proprietary code; pull your own copy from a device you own.
- The `.eink` waveform tables (`/usr/share/remarkable/GAL3_*.eink`) — also
  reMarkable's copyrighted data. The tooling here operates on files you pull
  from your own device; none are redistributed.

The disassembly excerpts under `disasm/` are short function-level listings of
reMarkable's library, included as evidence for the documented findings (fair-use
research annotation of a library the reader must supply themselves). They are
reMarkable's code, not the author's, and not licensed by this repo.

---

## Contents

- **`DISPLAY-STACK.md`** — the authoritative write-up. Architecture, swap API +
  measured timings, the EPScreenMode↔waveform-mode mapping gotcha, the `.eink`
  codec and structure, waveform editing, and the scheduling-vs-shorter-waveforms
  conclusion.
- **`disasm/`** — annotated function disassembly (Decompress, load_wf_data,
  getFrame, swapBuffers_impl) with a README mapping each to its finding.
- **`probes/`** — the on-device C++ probes (built against the reMarkable SDK +
  your own `libqsgepaper.so`; run under a takeover harness with xochitl stopped).
- **`tooling/`** — Python for the `.eink` format: `eink_codec.py` (byte-exact
  codec), `decode_report.py` (structure dump), `wf_transform.py` +
  `make_candidate.py` (phase-truncation editing), plus narrative docs
  (`CODEC.md`, `WAVEFORMS.md`, `SPEED_TRANSFORMS.md`, `OOB_FINDING.md`) and
  `physics_analysis.json`. The scripts expect a `GAL3_*.eink` you pull from your
  own device in the working directory.

## License

The author's original work in this repository — `DISPLAY-STACK.md`, the analysis
and documentation, and the probe/tooling **source code** — is released under the
**MIT License** (see `LICENSE`).

**Scope — what MIT does NOT cover.** The MIT grant applies only to the author's
own work. It does **not** cover, and the author does not purport to license:

- reMarkable's proprietary library `libqsgepaper.so` (not included in this repo);
- the short disassembly excerpts under `disasm/`, which are reMarkable's own code
  reproduced only as research annotation of a library the reader must supply from
  a device they own;
- reMarkable's `.eink` waveform data (not included in this repo).

Those remain the property of their respective owners.

If you combine the MIT-licensed material here with GPLv3 code such as
[`asivery/epfb-re`](https://github.com/asivery/epfb-re), the combined work is
governed by GPLv3 (MIT is GPL-compatible).

*This is a process/authorship record for independent, security-research-style
reverse engineering of hardware the author owns; it is not legal advice.*
