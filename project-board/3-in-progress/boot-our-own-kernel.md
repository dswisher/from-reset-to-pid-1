---
type: story
color: purple
depends_on:
  - call-c-from-stage-2
---

# Boot Our Own Kernel

Write Chapter 6. Where does the loader's job end? Have stage 2 load a separately built, freestanding 32-bit x86 kernel from the same raw disk image and hand it control. Give the kernel its own serial greeting so readers can see that execution has left the loader.

## Acceptance criteria

- [ ] A separate Chapter 6 lab builds stage 1, stage 2, and the kernel into one raw disk image without changing Chapter 5's lab. The build checks that each payload fits the sectors reserved for it.
- [ ] Stage 2 loads the kernel and hands it control at its documented entry point. The walkthrough distinguishes the kernel's disk location from its load address and explains when the disk read happens relative to the protected-mode switch.
- [ ] The walkthrough documents what the kernel can assume on entry: CPU mode and segments, stack, interrupt state, and any guarantees about memory initialization. It identifies which setup the kernel still owns.
- [ ] Tested `make` and QEMU commands produce a short transcript with distinct loader and kernel messages. Readers can change the kernel greeting, rebuild, and see only that line change.
- [ ] The chapter renders legibly in the PDF and points ahead to handling a CPU exception.

Keep the kernel to a serial greeting and halt. Exception handling, paging, filesystems, and the Linux handoff are out of scope.
