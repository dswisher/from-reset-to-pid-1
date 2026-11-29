---
type: story
color: purple
done: 2026-11-29
depends_on:
  - load-a-second-stage
---

# Enter Protected Mode

Write Chapter 4. Build a separate lab that starts with the two-stage BIOS boot from Chapter 3. Stage 1 loads stage 2 in real mode as before. Stage 2 switches to 32-bit protected mode and prints a serial message from its 32-bit entry point.

## Acceptance criteria

- [x] The lab gives tested commands to build and boot its raw disk image in QEMU without changing the Chapter 3 lab.
- [x] The chapter explains why BIOS disk reads happen before the switch, how the Global Descriptor Table (GDT) defines the code and data segments, and how setting `CR0.PE` and making a far jump reach the 32-bit entry point. It shows how stage 2 sets up its data segments and stack there.
- [x] A short expected serial transcript distinguishes real-mode output from 32-bit output without requiring a debugger. Readers can change the 32-bit greeting, rebuild, and see only that line change.
- [x] The walkthrough renders legibly in the PDF.

Keep the lab in assembly. Interrupt handling, paging, a C toolchain, and handing off to a separate payload or Linux are out of scope.
