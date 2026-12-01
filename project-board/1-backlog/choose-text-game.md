---
type: story
color: purple
---

# Choose the text game

The capstone builds and plays a small open-source text game inside the guest, and Chapter 20 runs a host-built copy from the shell. Choose that game now and use its source to work out what the guest's C library and kernel must provide. The outline suggests something like `trek`: dependency-light, and playable over a serial console without a full-screen terminal library such as curses.

## Walkthrough

1. Shortlist two or three candidates. For each, note its license, source size, language standard, dependencies, and whether it plays as plain line-by-line text over serial.
2. Build the leading candidate on the host with an ordinary compiler, and play it enough to confirm that it works without curses or terminal control codes.
3. List every C library function, header, and global it uses, for example from the undefined symbols in its object files. Note anything that needs more than basic file and console I/O: signals, time, random numbers, floating point, `fork`/`exec`, or environment variables.
4. Record where to fetch the chosen source, a pinned version or commit, a checksum, and the license.

## Acceptance criteria

- [ ] A short notes file compares the candidates and explains the choice.
- [ ] The chosen game is pinned to a version or commit with a checksum, and its license is recorded.
- [ ] The notes list the C library functions and headers the game needs, and flag any that imply kernel features beyond console and file I/O.
- [ ] The outline's open question about the game is updated to point to the decision.

Porting the game to our OS, writing a C library, and adding the game to the repository are out of scope.
