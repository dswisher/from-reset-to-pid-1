# From Reset to PID 1 — working outline

*Working outline for authors; not part of the rendered book. See the [project board](../project-board/) for implementation tasks. Chapter names, order, and scope may change as the labs take shape.*

Write a hands-on book about how a small Unix-like system comes to life. Start with a virtual machine and a boot sector, write a loader that starts our own kernel, and build up userspace one experiment at a time. Use Linux as a reference, not a binary compatibility target. At each handoff, ask: **Who runs next, and what does the previous stage have to leave behind?**

## Milestones

- **First chapter:** Launch QEMU, boot the supplied raw disk image, then rebuild it and see our own greeting in the host terminal.
- **Loader milestone:** Run both stages from one raw disk image, then enter 32-bit protected mode and call freestanding C from the same stage 2 binary.
- **Kernel milestone:** Boot a kernel we wrote. See a serial greeting, then deliberately trigger an exception and see the kernel report it.
- **PID 1 milestone:** Start our own `/init` in user mode from a preloaded RAM filesystem and have it print through a system call.
- **Userspace milestone:** Reach an interactive shell over serial, launch a host-built text game, and return to the shell when it exits.
- **Capstone:** Use a C compiler running inside the guest to build and run `hello.c`, then build and play a small open-source text game such as `trek`. The host can fetch and verify the pinned sources and put them in the boot image; the guest does the compiling. The compiler does not have to rebuild itself.

## Chapter roadmap

Let each chapter answer one question. End each runnable lab with a reproduction command, a short expected transcript, an experiment that changes one thing, and a note on where to resume. Keep the manuscript and runnable labs in sync at the same revision.

1. **Meet the Machine.** When I run QEMU and see a line in my terminal, what actually ran, and where? Launch the guest without a disk, then boot the supplied raw image. Trace `boot: hello` from the boot sector through the guest’s serial port to the host terminal. Use the greeting to distinguish the two runs rather than relying on exact firmware output. Finish by changing the greeting in `boot.asm`, rebuilding with NASM, and booting the modified image. No assembly background is needed.
2. **Debug the BIOS Handoff.** Where does the BIOS put the boot sector, and how can we tell when it starts running? Use QEMU’s debugging facilities to pause at the boot-sector entry point, compare the bytes in guest memory with the beginning of the supplied disk image, then resume and see `boot: hello`. Distinguish a disk offset from a guest memory address.
3. **Load a Second Stage.** How do we run more code than fits in one sector? Read a second stage from disk into memory, distinguish its disk location from its load address, and jump to it. Give the second stage its own serial greeting.
4. **Enter Protected Mode.** What has to change before our loader can run 32-bit code? Set up the CPU state, switch modes, and confirm that execution continues.
5. **Call C from Stage 2.** What does C need before it can run without an operating system? Link the mode-switch assembly and freestanding C into one stage 2 binary. Set up the stack, call `stage2_main()`, and print a greeting from C.
6. **Boot Our Own Kernel.** Where does the loader's job end? Have stage 2 load a separately built kernel and hand it control under a small, documented contract. Print a distinct greeting from the kernel over serial.
7. **Handle a CPU Exception.** What happens when kernel code faults? Install an exception handler, trigger a known exception deliberately, and report it over serial instead of silently rebooting.
8. **Reach PID 1.** What makes a program a userspace process? Set up memory protection and a minimal system call interface. Load `/init` from a preloaded RAM filesystem, enter user mode, and have it print through a system call.
9. **Run a Shell and a Game.** What does a program need from the kernel and C library? Add enough process, file, and serial console support for a simple shell to launch a host-built game and regain control when it exits.
10. **Build Inside the Guest.** What does a compiler need from our OS? Cross-build a small compiler for the guest, then use it to compile and run `hello.c` before building the game inside the guest.

## Scope and open questions

- Keep the target to 32-bit x86 in QEMU with a serial console. Preload programs and sources at boot, and use a writable RAM filesystem for build output. Graphics, networking, USB, and a persistent disk filesystem aren't required.
- Pick the exact game early and use its source to work out which C library functions the guest needs. Start with a dependency-light game that plays over serial without a full-screen terminal library.
- Investigate the compiler port early. TinyCC is a candidate because it includes an assembler and linker; check its 32-bit x86 support and what it expects from the OS and C library before committing to it.
- Use projects such as xv6 as references. When borrowing code, track its source and license.
- Chapter boundaries after the loader are tentative. Booting stock Linux can be a comparison exercise, but isn't on the critical path.
