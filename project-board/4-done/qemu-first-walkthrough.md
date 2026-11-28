---
type: story
color: purple
priority: high
depends_on:
  - quarto-book-setup
done: 2026-11-28
---

# Install QEMU and take a first look at the virtual PC

Add the opening of “Meet the machine” to the Quarto book: take a reader from installing QEMU to launching and exiting a virtual PC.

## Walkthrough

1. Install QEMU on one reference host (for example, `brew install qemu` on macOS with Homebrew). Run `qemu-system-x86_64 --version` and note the host OS, CPU architecture, and QEMU version you tested.
2. Try `qemu-system-x86_64 -accel tcg -nographic -nic none` without a disk. Record what you actually see, and confirm you can quit with `Ctrl-a` then `x`.
3. Add the steps to `book/`. Explain what each option does and distinguish the QEMU host process from the guest CPU, memory, and firmware. Describe where a raw disk image would fit and how guest serial bytes would reach the host terminal. Make clear that without a disk, there's no lab boot sector to print a message; exact firmware output can vary.
4. Render the updated book and follow the instructions as a reader would.

## Acceptance criteria

- [x] The book gives tested install and version-check commands for the reference host, a copyable launch command, a short description of expected behavior, and the exit keys.
- [x] The walkthrough explains what runs on the host, what runs in the guest, and how disk and serial I/O fit in. It renders legibly in the PDF.

Booting the supplied raw disk fixture and comparing that run against the no-disk run belong on a follow-up card. No guest OS or assembler is required here.
