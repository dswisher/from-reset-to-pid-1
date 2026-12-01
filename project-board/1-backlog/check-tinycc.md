---
type: story
color: purple
---

# Check TinyCC as the guest compiler

The capstone uses a C compiler running inside the guest to build `hello.c` and then the text game. TinyCC is the outline's candidate because it compiles, assembles, and links in a single program. Check its 32-bit x86 support, and work out what it expects from the OS and the C library, before committing to it.

## Walkthrough

1. Pin a TinyCC release or commit and record its license.
2. Build TinyCC on the reference host as a cross-compiler that produces 32-bit x86 ELF. Use it to compile `hello.c` to an object file, and confirm the output is 32-bit x86 ELF.
3. Work out what TinyCC needs in order to *run* in the guest: the C library functions and system calls it uses, such as file I/O, memory allocation, `mmap`, and environment variables. Note which are only needed for optional features like `tcc -run`.
4. Work out what TinyCC needs in order to *produce* programs: C library headers, a C library archive, startup objects such as `crt1.o`, its own runtime library `libtcc1.a`, and where it looks for each of them.
5. Note which C libraries TinyCC is known to work with, and anything that would make one a better fit for our guest than another.

## Acceptance criteria

- [ ] A short notes file records the pinned TinyCC version, its license, and tested steps to build the host cross-compiler and compile `hello.c` to a 32-bit x86 ELF object.
- [ ] The notes list the C library functions and system calls TinyCC needs to run, separating required ones from those used only by optional features.
- [ ] The notes list the files and directory layout TinyCC needs in the guest to compile and link a program.
- [ ] The notes recommend whether to commit to TinyCC, and the outline's open question about the compiler is updated to point to them.

Porting TinyCC to our OS, choosing or building the guest's C library, and running TinyCC inside the guest are out of scope.
