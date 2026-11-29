---
type: story
color: purple
priority: high
depends_on:
  - qemu-first-walkthrough
done: 2026-11-28
---

# Boot a Hello World disk image in QEMU

Create a tiny program that runs directly from a BIOS boot sector and prints `boot: hello` to the guest’s serial port. Use it to finish “Meet the Machine” by showing what changes when QEMU has a disk to boot from.

## Walkthrough

1. Check in the boot-sector source and a repeatable way to build a raw disk image containing it. Provide a ready-to-run image so readers can do the walkthrough without installing an assembler.
2. Boot the image with the same QEMU setup as the no-disk run, adding the disk attachment. Verify that `boot: hello` appears in the host terminal, that it does not appear without the disk, and that the same exit keys work.
3. Extend “Meet the Machine” with the image location, a copyable command, and a short expected transcript. Explain the handoff from SeaBIOS to the boot sector and how QEMU relays the guest program’s serial output to the host terminal.

## Acceptance criteria

- [x] A maintainer can regenerate the raw disk image from the checked-in source using documented steps.
- [x] A reader can boot the supplied image on the reference host without an assembler, recognize `boot: hello`, and exit QEMU.
- [x] The chapter contrasts the disk and no-disk runs, distinguishes the program’s message from firmware output, and renders legibly in the PDF.

No guest OS or second-stage loader is needed. Save the assembly and boot-sector layout walkthrough for a later card.
