---
type: story
color: purple
depends_on:
  - choose-text-game
  - check-tinycc
---

# Choose the guest C library

User programs in the guest need a C library: the text game uses one, TinyCC needs one to run, and programs that TinyCC builds inside the guest must link against one. TinyCC doesn't include a full C library. Use the requirement lists from the game and TinyCC cards to choose how the guest gets one, before the kernel's system-call interface takes shape in Chapter 13.

## Walkthrough

1. Merge the C library functions and headers that the game and TinyCC need into one list, noting which are needed first (by `/init` and the shell) and which only by TinyCC.
2. Compare at least these options against that list:
   - **musl**, which TinyCC supports directly but which makes Linux system calls, so the kernel would need to provide part of the Linux system-call interface or musl's system-call layer would need replacing.
   - **newlib**, which expects the OS to supply a small set of functions such as `_write`, `_sbrk`, and `_open`.
   - **A minimal library of our own**, in the style of xv6's user library.
   - **PDCLib** or another small library, if it covers enough of the list.
3. For each option, note its license, roughly how much code it adds, what it requires of our kernel, and how it builds with the `i686-elf` toolchain and with TinyCC.
4. Consider a staged plan, such as a minimal library of our own for Chapters 13–20 (user mode through the game) and a ported library for the compiler in Chapters 21 and 22. Check that the earlier library's system calls wouldn't have to be redesigned for the later one.

## Acceptance criteria

- [ ] A short notes file holds the merged requirement list and the comparison of options.
- [ ] The notes recommend a library, or a staged plan, and list the system calls the kernel must provide for it.
- [ ] Any library to be borrowed is pinned to a version, with its source and license recorded.
- [ ] The outline's scope and open questions are updated to reflect the decision, and follow-up cards are suggested for the work it implies.

Porting or writing the library, and implementing system calls, are out of scope.
