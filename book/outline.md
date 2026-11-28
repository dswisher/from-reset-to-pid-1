# From Reset to PID 1 — working outline

*Working outline for authors; not part of the rendered book. See the [project board](../project-board/) for implementation tasks. Chapter names, order, and scope may change as the labs take shape.*

Write a hands-on book about how a small Linux system comes to life. Start with a virtual machine and a boot sector, write a loader that starts a real Linux kernel, and build up userspace one experiment at a time. At each handoff, ask: **Who runs next, and what does the previous stage have to leave behind?**

## Milestones

- **First chapter:** Launch QEMU, boot a supplied raw disk image, and explain how a recognizable message gets from the guest to the host terminal.
- **Core milestone:** Boot an existing Linux kernel and initramfs from our disk image with our own loader. Reach an `/init` we wrote and explain the handoffs from firmware to loader to kernel to userspace.
- **Capstone:** Boot to an interactive shell. From inside the guest, download and verify a pinned release of a small open-source text game, compile it, and play it. Favor a dependency-light C game that works over the serial console; NetHack is a stretch goal.

## Provisional outline

| Part | Possible chapters or labs | Working checkpoint |
| --- | --- | --- |
| I. The First Byte | **Meet the machine**; let the firmware go first; inspect the handoff; assemble a boot sector that writes to serial | Our own boot sector prints to the host terminal |
| II. A Loader of Our Own | Read a second stage from disk; distinguish disk offsets from memory addresses; enter protected mode and hand off to a tiny payload | Our two stages run from one raw image |
| III. Hand Off to Linux | Boot Linux directly as a reference; write `/init`; pass Linux the boot parameters, command line, and initramfs; remove the shortcut | Our loader starts the same Linux payload and reaches `/init` |
| IV. Make It Unix | Start and reap children; use pipes and file descriptors; mount `/proc`; explore devices, terminals, and shell job control; change one kernel setting | An interactive shell and a set of small, reproducible experiments |
| V. Build Something Inside | Get the guest online; install the tools and build hello-world; download, compile, and run the game | A game built and played inside the system we booted |

Let each chapter answer one question. End each runnable lab with a reproduction command, a short expected transcript, an experiment that changes one thing, and a note on where to resume. Keep the manuscript and runnable labs in sync at the same revision.

## First chapter: Meet the machine

**Reader question:** When I run QEMU and see a line in my terminal, what actually ran, and where?

Start by launching and exiting a virtual PC without a disk. Distinguish the QEMU host process from the guest CPU, memory, and firmware. Then boot the supplied raw disk fixture and trace its distinctive message: the BIOS loads the boot sector, the sector writes to the virtual serial port, and QEMU routes those bytes to the host terminal. Compare the two runs by looking for the fixture’s message, not by expecting identical firmware output on every setup.

Readers don’t need Linux, a compiler, or x86 assembly for this chapter. Leave them with the next question: where in memory does the BIOS load code from disk, and how can we see it?
