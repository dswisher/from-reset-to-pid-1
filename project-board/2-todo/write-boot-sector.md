---
type: story
color: purple
depends_on:
  - catch-bios-handoff
---

# Write a Boot Sector

Write Chapter 3 of “The First Byte.” Use the fixture source from Chapter 1 to teach just enough assembly and boot-sector layout for readers to build and boot a sector with their own serial greeting.

## Acceptance criteria

- [ ] The chapter documents the assembler prerequisites and gives tested commands to build the sector, produce a raw disk image, and boot it in QEMU.
- [ ] The chapter explains what makes the sector bootable in this lab and how the program sends bytes to the guest’s serial port.
- [ ] The reader can change the greeting, rebuild, and see the new message in the host terminal. The walkthrough renders legibly in the PDF.

Loading a second stage belongs in Part II.
