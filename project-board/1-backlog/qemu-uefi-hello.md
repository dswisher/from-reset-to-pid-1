---
type: story
color: purple
priority: low
depends_on:
  - qemu-boot-sector-hello
---

# Boot a UEFI Hello World image in QEMU

Create a small x86-64 UEFI application that prints `uefi: hello` through the firmware console. Boot it in QEMU with OVMF as an optional companion to the SeaBIOS boot-sector demo in “Meet the Machine.”

## Walkthrough

1. Write the application in Zig, using UEFI's `ConOut->OutputString` for the greeting. Put the compiled executable at `EFI/BOOT/BOOTX64.EFI` on a FAT volume in a bootable disk image.
2. Check in the source, a ready-to-run image, and documented steps to rebuild it. Readers should only need QEMU and OVMF, not Zig or disk-image tools.
3. On the reference Apple Silicon Mac, use the OVMF firmware bundled with Homebrew QEMU to boot the image. Verify that OVMF launches the application without typing a command in the UEFI shell, the greeting appears in the host terminal, and **Ctrl+A**, then **x** exits QEMU.
4. Add **Extra Credit: Boot with UEFI** at the end of Chapter 1, “Meet the Machine.” Give the image location, a copyable command, and a short expected transcript. Explain how OVMF finds and loads an EFI executable by path, unlike SeaBIOS loading and executing a boot sector. Keep the Zig build and image-making steps in the lab README.

## Acceptance criteria

- [ ] A maintainer can rebuild the EFI executable and disk image from the checked-in source using documented steps.
- [ ] A reader can boot the supplied image with OVMF on the reference host, see `uefi: hello` in the terminal without launching it manually, and exit QEMU.
- [ ] The optional chapter section identifies the firmware files, gives a tested launch command that leaves the installed firmware files unchanged, and contrasts the two firmware handoffs. The command and transcript render legibly in the PDF.

Secure Boot, a guest OS, and a second-stage loader are out of scope.
