---
type: story
color: purple
depends_on:
  - qemu-boot-sector-hello
---

# Debug the BIOS Handoff

Write Chapter 2, “Debug the BIOS Handoff.” Use the supplied disk image from Chapter 1 to show where the BIOS puts the boot sector and how to tell when control reaches it.

## Acceptance criteria

- [ ] The chapter gives tested steps to pause the guest at the boot-sector entry point and inspect the bytes in guest memory.
- [ ] The reader can compare those bytes with the start of the raw disk image and explain the difference between a disk offset and a guest memory address.
- [ ] The reader can resume execution, see `boot: hello`, and exit QEMU. The walkthrough renders legibly in the PDF.
