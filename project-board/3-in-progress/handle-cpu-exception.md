---
type: story
color: purple
depends_on:
  - boot-our-own-kernel
---

# Handle a CPU Exception

Write Chapter 7. What happens when kernel code faults? Give the kernel its own GDT and an Interrupt Descriptor Table (IDT) with handlers for the 32 CPU exception vectors. Trigger a known exception on purpose and have the kernel report it over serial, instead of letting the machine reset.

## Acceptance criteria

- [ ] A separate Chapter 7 lab builds on Chapter 6's lab without changing it, and its Makefile has a `run` target like the other labs.
- [ ] Before the kernel has an IDT, the chapter shows what a fault does: the CPU escalates to a triple fault and QEMU resets the guest. The chapter shows how to see this with QEMU options such as `-no-reboot` and `-d int,cpu_reset`.
- [ ] The kernel loads its own GDT and reloads every segment register, so it no longer depends on the loader's GDT in stage 2's memory. The walkthrough explains why.
- [ ] The kernel installs an IDT covering vectors 0–31 and loads it with `lidt`. The walkthrough explains interrupt gates, the selector and flags in each entry, and which vectors push an error code.
- [ ] The handler reports at least the vector number, its name, the error code, and the faulting `EIP` in hex over serial, then halts. The walkthrough explains why the handler halts rather than returning.
- [ ] Tested `make` and QEMU commands produce a short transcript showing the loader lines, the kernel greeting, and the exception report. Readers can match the reported `EIP` to the faulting instruction using `i686-elf-objdump -d` on the kernel ELF file.
- [ ] An exercise changes which exception is triggered and shows the report change.
- [ ] The chapter renders legibly in the PDF, ends with a handoff summary of what the kernel has now set up, and points ahead to hardware interrupts.

Hardware interrupts, PIC remapping, the timer, `sti`, a TSS, and recovering from or resuming after an exception are out of scope.

## Design notes

These are recommendations, not acceptance criteria. Revisit any of them while doing the card.

### Which exception to trigger

- **Recommended: `ud2` (#UD, vector 6).** The instruction exists to raise an exception, so the result is predictable. Emit it with inline assembly or `__builtin_trap()`.
- Avoid dividing by zero in C. It's undefined behavior, so GCC may remove it or fold it at compile time. If the exercise uses #DE (vector 0), raise it with inline assembly.
- Good exercise candidates: #DE from a `div` by zero in assembly, or #GP (vector 13) from loading a bad selector into a segment register. #GP pushes a nonzero error code, which shows why error codes matter.
- `int3` (#BP, vector 3) is a *trap*: the saved `EIP` is the instruction after it, not the instruction that caused it. That makes a good experiment comparing traps with faults. Keep the handler halting either way.

### The kernel's GDT

- Copy the loader's flat descriptors so the selectors stay `0x08` and `0x10` and the handoff contract doesn't change.
- After `lgdt`, far-jump to reload `CS` and load the data selector into `DS`, `ES`, `FS`, `GS`, and `SS`. Until it does, the CPU is still using descriptors cached from the loader's table.
- Do it early in `kernel_entry` or in C before installing the IDT, since IDT gates name the code selector.

### Entry stubs and the saved frame

- The CPU pushes an error code for vectors 8, 10–14, 17, 21, 29, and 30, and not for the others. Have each stub push a dummy zero when the CPU doesn't, then push the vector number, so every exception reaches a common stub with the same stack layout. A NASM macro for each case keeps the 32 stubs short.
- The common stub saves the general registers (`pusha`) and data segment registers, loads the kernel data selector, and calls a C handler with a pointer to the saved frame. Define a C `struct` whose fields match the push order exactly, and document the layout in the walkthrough.
- Keep `ESP` 16-byte aligned before the `call`, as in Chapters 5 and 6. The CPU's pushes leave it misaligned, so align it in the common stub.
- Use interrupt gates (type `0x8E`: present, DPL 0, 32-bit) so the CPU clears `IF` on entry. Interrupts are already off; this keeps them off when Chapter 8 turns them on.
- Write the stubs as if the handler might return (pop, discard the vector and error code, `iret`), even though this chapter's handler halts. Chapter 8 reuses the same path for hardware interrupts, which do return.

### Reporting without printf

- The kernel needs a way to print a 32-bit value in hex, such as `serial_put_hex32`. Keep it small and specific rather than writing a `printf`. Give the names of the 32 vectors in a table of strings, marking the reserved ones.
- Print enough to locate the fault: vector, name, error code, `EIP`, `CS`, and `EFLAGS`. Printing all general registers is optional.

### Why halt

- Returning from a fault restarts the faulting instruction, so returning from a #UD or #DE handler would fault again forever. Recovering needs a decision this kernel can't make yet, such as killing the faulting process (Chapter 13 onward).
- Halt with `cli` and then `hlt` in a loop. `cli` doesn't block non-maskable interrupts, and one can wake the CPU from `hlt`, so the loop jumps back to `hlt`.

### Things to watch for

- A double fault (vector 8) usually means the handler path itself faulted, for example from a bad IDT entry. Without a TSS and a separate stack, a double fault on a broken stack can still triple-fault. Mention this, but don't fix it here; Chapter 13 adds the TSS.
- The legacy PIC sends hardware interrupts on vectors 8–15 by default, the same numbers as some CPU exceptions. That doesn't matter while interrupts stay disabled, but the chapter should mention it as the reason Chapter 8 remaps the PIC.
- The kernel may need its own `memset` once it clears the IDT or copies structures. Add it to the kernel rather than reaching into the loader.
- The kernel image will grow past 512 bytes. It still fits in `KERNEL_SECTORS`, and the build check from Chapter 6 will catch it if it doesn't.

### References

- Intel SDM Volume 3, Chapter 6 ("Interrupt and Exception Handling"), for the vector table, error codes, and the gate descriptor format.
- xv6's `trapasm.S`, `vectors.pl`, and `trap.c` use the same push-vector, common-stub, C-handler structure.
- OSDev wiki: "Interrupt Descriptor Table" and "Exceptions".
