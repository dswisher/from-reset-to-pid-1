---
type: story
color: purple
done: 2026-11-29
depends_on:
  - enter-protected-mode
---

# Call C from Stage 2

Write Chapter 5. Start writing the loader in C without adding a third boot stage. Stage 1 still loads a single stage 2 binary in real mode. That binary combines the assembly that enters 32-bit protected mode with freestanding C. Once the assembly has set up the CPU and stack, it calls `stage2_main()`, which prints a serial greeting.

## Acceptance criteria

- [x] The chapter documents the tools needed to cross-build for 32-bit x86, including on Apple Silicon. Tested `make` and QEMU commands build and boot a separate lab image without changing Chapter 4's lab.
- [x] The build assembles and compiles separate object files, then links them into one flat stage 2 binary with the assembly entry point first, at the address where stage 1 loads it. The build rejects a stage 2 that is larger than stage 1 is configured to read.
- [x] The walkthrough explains what the assembly sets up before calling C, including the calling convention and stack alignment, and why freestanding C cannot assume an operating system or standard library.
- [x] A short expected serial transcript identifies the greeting from C. Readers can edit the C greeting, rebuild, and verify the change in QEMU without a debugger.
- [x] The walkthrough renders legibly in the PDF.

A separately loaded payload, filesystems, and the Linux handoff are out of scope.
