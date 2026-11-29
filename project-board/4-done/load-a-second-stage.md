---
type: story
color: purple
done: 2026-11-29
depends_on:
  - write-boot-sector
---

# Load a Second Stage

Write Chapter 3. Show how a BIOS boot sector can run code that isn't part of the first sector. Build a separate lab image with a fixed disk layout: stage 1 uses a BIOS disk read to load a small, separately assembled stage 2 into guest memory, then jumps to it. Stage 2 prints its own serial greeting so readers can see that the handoff worked.

## Acceptance criteria

- [x] The lab has repeatable commands to assemble both stages, build one raw disk image, and boot it in QEMU without changing Chapter 1's fixture.
- [x] The chapter explains where stage 2 lives on disk, where stage 1 loads it in guest memory, and how control reaches it. The walkthrough does not require a debugger.
- [x] A short expected transcript distinguishes stage 1 from stage 2. Readers can change the stage 2 greeting, rebuild, and see the new message.
- [x] The walkthrough renders legibly in the PDF.

Keep both stages in real mode. Filesystems, protected mode, and the Linux handoff are out of scope.
