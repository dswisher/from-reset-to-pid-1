# From Reset to PID 1 — working outline

*Working outline for authors; not part of the rendered book. See the [project board](../project-board/) for implementation tasks. Chapter names, order, and scope may change as the labs take shape.*

Write a hands-on book about how a small Linux system comes to life. Start with a virtual machine and a boot sector, write a loader that starts a real Linux kernel, and build up userspace one experiment at a time. At each handoff, ask: **Who runs next, and what does the previous stage have to leave behind?**

## Milestones

- **First chapter:** Launch QEMU, boot the supplied raw disk image, then rebuild it and see our own greeting in the host terminal.
- **Loader milestone:** Run both stages of our loader from one raw disk image.
- **Core milestone:** Boot an existing Linux kernel and initramfs from our disk image with our own loader. Reach an `/init` we wrote and explain the handoffs from firmware to loader to kernel to userspace.
- **Userspace milestone:** Boot to an interactive shell and run small, reproducible experiments inside the guest.
- **Capstone:** From inside the guest, download and verify a pinned release of a small open-source text game, compile it, and play it. Favor a dependency-light C game that works over the serial console; NetHack is a stretch goal.

## Chapter roadmap

Let each chapter answer one question. End each runnable lab with a reproduction command, a short expected transcript, an experiment that changes one thing, and a note on where to resume. Keep the manuscript and runnable labs in sync at the same revision.

1. **Meet the Machine.** When I run QEMU and see a line in my terminal, what actually ran, and where? Launch the guest without a disk, then boot the supplied raw image. Trace `boot: hello` from the boot sector through the guest’s serial port to the host terminal. Use the greeting to distinguish the two runs rather than relying on exact firmware output. Finish by changing the greeting in `boot.asm`, rebuilding with NASM, and booting the modified image. No assembly background is needed.
2. **Debug the BIOS Handoff.** Where does the BIOS put the boot sector, and how can we tell when it starts running? Use QEMU’s debugging facilities to pause at the boot-sector entry point, compare the bytes in guest memory with the beginning of the supplied disk image, then resume and see `boot: hello`. Distinguish a disk offset from a guest memory address.
3. **Load a Second Stage.** How do we run more code than fits in one sector? Read a second stage from disk into memory, distinguish its disk location from its load address, and jump to it. Give the second stage its own serial greeting.
4. **Enter Protected Mode.** What has to change before our loader can run 32-bit code? Set up the CPU state, switch modes, and confirm that execution continues.
5. **Hand Off to a Payload.** What can the next program assume when it starts? Define a small handoff contract and test it with a separately built payload that reports what it received.
6. **Boot a Known-Good Kernel.** How can we tell whether a boot failure is in our loader or in the Linux setup? Use QEMU’s direct kernel boot as a diagnostic shortcut and establish a working kernel and initramfs.
7. **Write the First Userspace Program.** What does Linux run after it starts? Put our own `/init` in the initramfs and have it report that it is running as PID 1.
8. **Boot Linux from Our Disk.** What must our loader leave behind for Linux? Load the same kernel and initramfs from disk, pass the boot parameters and command line, and reach the same `/init` without QEMU’s shortcut.

## Later labs

Chapter boundaries after the Linux handoff are still open.

- **Explore userspace:** Start and reap children, use pipes and file descriptors, mount `/proc`, explore devices, terminals, and shell job control, and change one kernel setting.
- **Build inside the guest:** Get the guest online, install build tools, compile hello-world, then download, verify, build, and play the capstone game.
