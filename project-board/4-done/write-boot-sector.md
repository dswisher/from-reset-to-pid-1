---
type: story
color: purple
done: 2026-11-28
---

# Write a Boot Sector

Add to Chapter 1 of “The First Byte.” by having the user install nasm and change the greeting.

## Acceptance criteria

- [x] The chapter documents the assembler prerequisites and gives tested commands to build the sector, produce a raw disk image, and boot it in QEMU.
- [x] The chapter explains what makes the sector bootable in this lab and how the program sends bytes to the guest’s serial port.
- [x] The reader can change the greeting, rebuild, and see the new message in the host terminal. The walkthrough renders legibly in the PDF.

Loading a second stage belongs in a later chapter.
