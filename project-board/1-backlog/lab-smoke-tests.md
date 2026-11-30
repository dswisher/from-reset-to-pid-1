---
type: story
color: purple
depends_on:
  - call-c-from-stage-2
---

# Add smoke tests for the labs

Add one command that builds every runnable lab, boots each disk image in QEMU without a display, and checks the guest's serial output for the lines its chapter shows. A maintainer can then confirm that every chapter's "tested commands" still work after a change, without booting each lab by hand.

## Walkthrough

1. Give each lab a small list of the serial lines its chapter's transcript expects, for example `boot: hello` for Chapter 1 or the three stage lines for Chapter 5. Match the lab's own messages, not the firmware output, which can vary.
2. Add a script or `make check` target that runs each lab's `make` and boots its image with something like `-display none -serial stdio -nic none`. The guests halt instead of exiting, so stop QEMU after the expected lines appear or a timeout expires.
3. Build in a scratch copy or output directory so the check doesn't overwrite the tracked `labs/01-boot-hello/boot.img`. Also check that rebuilding `boot.asm` reproduces the checked-in image byte for byte.
4. Document the command and its prerequisites in the README.

## Acceptance criteria

- [ ] One documented command builds and boots every runnable lab and exits nonzero if any build fails or any expected line is missing.
- [ ] A failure names the lab and shows what the guest printed. Changing a greeting in a lab's source without updating its expected lines makes the check fail.
- [ ] The check confirms that `boot.img` rebuilds identically from `boot.asm` and leaves the working tree unchanged.
- [ ] Adding a lab for a new chapter needs only a new expected-output list and, if needed, a line in the check script.

Running the check in GitHub Actions is out of scope. It can be a follow-up card once the Pages workflow exists, since CI would also need NASM, QEMU, and a 32-bit x86 cross-compiler.
