# From Reset to PID 1 — working outline

*Working outline for authors; not part of the rendered book. See the [project board](../project-board/) for implementation tasks. Chapter names, order, and scope may change as the labs take shape.*

Write a hands-on book about how a small Unix-like system comes to life. Start with a virtual machine and a boot sector, write a loader that starts our own kernel, and build up userspace one experiment at a time. Use Linux as a reference, not a binary compatibility target. At each handoff, ask: **Who runs next, and what does the previous stage have to leave behind?**

## Milestones

- **First chapter:** Launch QEMU, boot the supplied raw disk image, then rebuild it and see our own greeting in the host terminal.
- **Loader milestone:** Run both stages from one raw disk image, then enter 32-bit protected mode and call freestanding C from the same stage 2 binary.
- **Kernel milestone:** Boot a kernel we wrote. See a serial greeting, then deliberately trigger an exception and see the kernel report it.
- **Interrupts milestone:** Watch timer ticks arrive and see typed characters echoed by an interrupt handler rather than a polling loop.
- **Memory milestone:** Print the machine's memory map, turn on paging, and allocate memory from a kernel heap. Touch an unmapped address and see the kernel report the page fault.
- **Multitasking milestone:** Run two kernel threads whose output interleaves because the timer preempts them.
- **PID 1 milestone:** Start our own `/init` in user mode from a preloaded RAM disk and have it print through a system call.
- **Process milestone:** Have `/init` start a child process, wait for it, and report its exit status.
- **File system milestone:** Have one process write a file and another read it back, both through file descriptors.
- **Userspace milestone:** Reach an interactive shell over serial, run a pipeline, launch a host-built text game, and return to the shell when it exits.
- **Capstone:** Use a C compiler running inside the guest to build and run `hello.c`, then build and play a small open-source text game such as `trek`. The host can fetch and verify the pinned sources and put them in the boot image; the guest does the compiling. The compiler does not have to rebuild itself.

## Chapter roadmap

Let each chapter answer one question. End each runnable lab with a reproduction command, a short expected transcript, an experiment that changes one thing, and a note on where to resume. Keep the manuscript and runnable labs in sync at the same revision.

### Part I: From reset to a kernel

1. **Meet the Machine.** When I run QEMU and see a line in my terminal, what actually ran, and where? Launch the guest without a disk, then boot the supplied raw image. Trace `boot: hello` from the boot sector through the guest’s serial port to the host terminal. Use the greeting to distinguish the two runs rather than relying on exact firmware output. Finish by changing the greeting in `boot.asm`, rebuilding with NASM, and booting the modified image. No assembly background is needed.
2. **Debug the BIOS Handoff.** Where does the BIOS put the boot sector, and how can we tell when it starts running? Use QEMU’s debugging facilities to pause at the boot-sector entry point, compare the bytes in guest memory with the beginning of the supplied disk image, then resume and see `boot: hello`. Distinguish a disk offset from a guest memory address.
3. **Load a Second Stage.** How do we run more code than fits in one sector? Read a second stage from disk into memory, distinguish its disk location from its load address, and jump to it. Give the second stage its own serial greeting.
4. **Enter Protected Mode.** What has to change before our loader can run 32-bit code? Set up the CPU state, switch modes, and confirm that execution continues.
5. **Call C from Stage 2.** What does C need before it can run without an operating system? Link the mode-switch assembly and freestanding C into one stage 2 binary. Set up the stack, call `stage2_main()`, and print a greeting from C.
6. **Boot Our Own Kernel.** Where does the loader's job end? Have stage 2 load a separately built kernel and hand it control under a small, documented contract. Print a distinct greeting from the kernel over serial.

### Part II: Kernel foundations

7. **Handle a CPU Exception.** What happens when kernel code faults? Install an exception handler, trigger a known exception deliberately, and report it over serial instead of silently rebooting.
8. **Take a Hardware Interrupt.** How does the kernel find out that something happened outside the CPU? Remap the legacy PIC so device interrupts don't collide with CPU exceptions, program the PIT to tick at a known rate, and handle serial receive interrupts. Print a periodic tick count and echo typed characters. Experiment: mask the timer line and see the ticks stop.
9. **Find the Memory.** How much RAM does the machine have, and which parts are free to use? Have stage 2 collect the BIOS E820 memory map before leaving real mode and pass it through the handoff contract. Mark the kernel, loader leftovers, and reserved regions as used, then write a physical page-frame allocator. Print the map and allocate and free frames.
10. **Turn On Paging.** What changes once every address goes through a page table? Build a page directory and page tables, map the kernel, and enable paging without losing the next instruction. Report page faults with the faulting address from `CR2`. Distinguish virtual from physical addresses. Experiment: unmap a page and touch it.
11. **Give the Kernel a Heap.** How does the kernel get memory of an arbitrary size? Build `kmalloc` and `kfree` on top of the page-frame allocator and page tables. Use it to replace fixed-size static tables where that helps later chapters.
12. **Run Two Things at Once.** What does it take to stop one task and resume another? Save and restore registers and stacks in a context switch, run two kernel threads, and let the timer preempt them with a round-robin scheduler. Show why shared data now needs protection, using interrupt disabling on our single CPU.

### Part III: Processes and files

13. **Enter User Mode.** What stops a program from doing whatever it likes? Add user code and data segments, a TSS so interrupts land on a kernel stack, and a user address space. Add a system call entry through `int 0x80` and a `write` call. Run a tiny user program embedded in the kernel, then show what happens when it runs a privileged instruction or touches kernel memory.
14. **Reach PID 1.** Where does the first program come from? Have the loader place a RAM disk image built on the host next to the kernel. Find `/init` in it, load it as an ELF executable into its own address space, and run it as PID 1 printing through a system call.
15. **Make New Processes.** How does one process become two? Add a process table with `fork`, `exec`, `exit`, `wait`, and `getpid`, plus `sbrk` for a user heap. Pass `argv` on the new process's stack. Handle zombies, and reparent orphans to PID 1. Have `/init` start a child and report its exit status.
16. **Add a File System.** What is a file once the kernel has one? Add per-process file descriptor tables and a small virtual file system layer with inodes, path lookup, and directories. Expose the RAM disk's contents, and add a writable in-memory file system for new files. Support `open`, `read`, `write`, `close`, `lseek`, `stat`, `mkdir`, and `unlink`. Files don't survive a reboot; that's enough to compile inside the guest. Experiment: write a file from one process and read it from another.
17. **Talk to a Terminal.** What sits between the serial port and a program calling `read`? Turn the serial driver into a console device with a line discipline: echo, backspace, and line buffering. Let Ctrl-C stop the foreground program, using the smallest signal mechanism that works.

### Part IV: Userspace and the capstone

18. **Bring a C Library.** What does ordinary C code expect beyond the kernel? Provide startup code that sets up `argc`, `argv`, and the environment, plus `stdio`, `malloc` on top of `sbrk`, and the string functions. Cross-build user programs against it on the host and rebuild `/init` with it.
19. **Run a Shell.** What does a shell actually do? Read a line, split it into words, `fork`, `exec`, and `wait`. Add `pipe` and `dup` so the shell can redirect output and run `a | b`. Make the shell the program that `/init` starts.
20. **Play a Game.** What's missing when we run a real program? Cross-build the chosen text game, add the system calls and library functions it needs, launch it from the shell, and return to the shell when it exits.
21. **Port a Compiler.** What does a compiler need from our OS? Cross-build a small compiler for the guest, and put its headers and runtime library in the RAM disk. Run it inside the guest far enough to report its version and compile an empty file.
22. **Build Inside the Guest.** Can the system build its own programs? Use the guest compiler to compile and run `hello.c`, then build the game from its pinned sources and play it.

### Optional chapters

These aren't on the critical path to the capstone. Write them once the main path works, or leave them as extra credit.

- **Keep Files Across a Reboot.** Write an ATA PIO disk driver and a simple on-disk file system, so build output survives a reboot.
- **Boot Linux the Same Way.** Boot a stock Linux kernel and initramfs under the same QEMU setup and compare its handoff and its early boot steps with ours.
- **Boot with UEFI.** Compare a UEFI application's start with the BIOS boot sector path from Chapter 1.

## Scope and open questions

- Keep the target to a single 32-bit x86 CPU in QEMU with a serial console. Graphics, networking, USB, and multiprocessor support aren't required.
- Preload programs and sources at boot, and use a writable RAM file system for build output. A persistent disk file system is optional.
- Pick the exact game early and use its source to work out which C library functions the guest needs. Start with a dependency-light game that plays over serial without a full-screen terminal library.
- Investigate the compiler port early. TinyCC is a candidate because it includes an assembler and linker; check its 32-bit x86 support and what it expects from the OS and C library before committing to it.
- Decide whether to write a minimal C library, port an existing one, or start with our own and switch to a port later. The answer shapes the system call interface from Chapter 13 onward.
- **Decided in Chapter 6:** the kernel runs in the higher half once paging is on in Chapter 10. It is loaded at physical `0x100000` and runs at virtual `0xC0100000` (base `0xC0000000`, Linux's 3 GB/1 GB split; xv6 uses `0x80000000`). User programs get `0x00001000`–`0xBFFFFFFF`, with page zero unmapped. The first 1 MB and the kernel image stay reserved. The loader contract doesn't change: paging off, kernel at physical `0x100000`.
- Choose the RAM disk format, such as `tar` or `cpio`, which host tools can build.
- Decide whether to write the shell or port a small one.
- Use [xv6](https://pdos.csail.mit.edu/6.828/2018/xv6.html) as the main reference for Parts II and III. Its [x86 source](https://github.com/mit-pdos/xv6-public) and the [x86 edition of its book](https://pdos.csail.mit.edu/6.828/2018/xv6/book-rev11.pdf) match our 32-bit x86 target; later editions moved to [RISC-V](https://github.com/mit-pdos/xv6-riscv). The [OSDev wiki](https://wiki.osdev.org/) covers hardware details. When borrowing code, track its source and license.
- Chapter boundaries after the loader are tentative.
