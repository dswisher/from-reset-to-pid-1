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

## Design notes

Recommendations from the project review. They aren't acceptance criteria; revisit any of them while doing the card.

### The 1 MB limit

Two separate limits apply, and neither is permanent:

- **BIOS disk reads only reach real-mode addresses.** `INT 13h` writes to a segment:offset buffer, so it can't put data at or above 1 MB. Usable low memory runs from about `0x500` to `0x9FC00`; `0xA0000`–`0xFFFFF` is video memory and ROM.
- **A20 must be on for addresses at or above 1 MB.** With A20 off, address bit 20 is forced to zero, so `0x100500` aliases `0x000500`. A test boot sector showed that QEMU with SeaBIOS hands off with A20 already **enabled**. Other firmware and real hardware may not, so the loader should check, try to enable A20 (for example through port `0x92`), and stop with a serial error if it can't.

Once A20 is on, protected mode's flat 4 GB segments reach all guest RAM (128 MB by default in QEMU). So 1 MB limits only where the BIOS can write, not where the kernel can live.

### Where to load the kernel

**Recommended:** read the kernel in real mode into a low buffer (for example `0x10000`), switch to protected mode, then have stage 2's C code copy it to `0x100000` and jump to it. Link the kernel at `0x100000`.

- This gives the kernel a permanent home that later chapters won't have to move. It's the conventional address used by Linux and Multiboot loaders, and it keeps low memory free for the loader and BIOS data.
- It gives stage 2's C code its first real job, and the chapter's question answers itself: the loader's job ends once the kernel is in place and the CPU is in the documented state.
- The low buffer caps the kernel at roughly 500 KB, which is plenty for a long time. The RAM filesystem image in Chapter 8 can reuse the same copy in chunks. Alternatives for later: unreal mode, or an ATA PIO disk driver in stage 2.

**Simpler alternative:** link and load the kernel at `0x10000` and jump straight there. No A20 work or copy is needed now, but the kernel will have to be relinked and the loader changed later.

### Reading the kernel

- Stage 2's real-mode code reads the kernel, using the boot drive number in `DL` from stage 1, before the protected-mode switch. Stage 1 still reads only stage 2.
- Give each payload a fixed disk layout from Makefile constants: stage 2 starts at LBA 1 and spans `STAGE2_SECTORS`, and the kernel starts at `1 + STAGE2_SECTORS` and spans `KERNEL_SECTORS`. Have the build reject a payload larger than its reservation, as Chapter 5 does.
- Read in a loop. Keep each `INT 13h` request to at most 127 sectors and within one 64 KB segment, and advance the buffer segment between reads. Check the carry flag on every read.
- Stage 2 will probably grow past one sector, so raise `STAGE2_SECTORS` as needed.

### Kernel format

**Recommended: a flat binary** for this chapter, built the same way as Chapter 5's stage 2: a linker script places the entry point first and asserts it's at the load address, and `objcopy` writes the binary. Reading ELF headers can come later, when there's a reason to load separate segments.

Unlike stage 2, the kernel will soon have a `.bss` section (stacks and tables in Chapter 7). `objcopy -O binary` doesn't store `.bss`, so the kernel's entry code should zero it using linker-script symbols. That keeps `.bss` the kernel's job rather than part of the loader contract.

### Handoff contract (draft)

What the kernel can assume on entry:

- 32-bit protected mode, paging off, interrupts disabled, A20 enabled.
- Flat segments from the **loader's** GDT: `CS` = `0x08`, and `DS`, `ES`, `FS`, `GS`, `SS` = `0x10`. The loader's GDT lives in stage 2's memory, so the kernel should load its own GDT before reusing low memory.
- No usable stack: the kernel sets `ESP` to a stack of its own before calling C.
- COM1 configured for 115200 baud, 8N1.
- The kernel image copied to `0x100000`, with execution starting at its first byte. `.bss` is not zeroed.
- Optionally, a magic value in `EAX` so the kernel can tell it was started by our loader. `EBX` can later carry a pointer to boot information, such as a memory map.

What the kernel still owns: its stack, its GDT, zeroing `.bss`, the interrupt table (Chapter 7), and paging (Chapter 8).

### Compiler support routines

- GCC can emit calls to `memcpy`, `memset`, `memmove`, and `memcmp` even with `-ffreestanding`, for example when copying a struct. The freestanding environment has to provide them. Stage 2's copy to `0x100000` is a natural place to add small C versions of `memcpy` and `memset`. The kernel will need its own copies.
- Some operations on 32-bit x86, such as 64-bit division, call helpers in `libgcc`. Link it when needed, using the path from `i686-elf-gcc -print-libgcc-file-name`.

### Looking ahead

The kernel will need to know how much RAM exists before Chapter 8 sets up paging and allocation. That information comes from the BIOS (`INT 15h`, `EAX = E820h`), so the loader must collect it in real mode and pass it through the handoff. It isn't needed for this card, but the `EBX` boot-information pointer above leaves room for it.
