ENTRY(kernel_entry)

SECTIONS
{
    /* The physical address where stage 2 copies the kernel. Paging is off,
       so the kernel also runs here until Chapter 10 moves it to the higher
       half. */
    . = KERNEL_LOAD;
    .text : { *(.text.entry) *(.text .text.*) }
    .rodata : { *(.rodata .rodata.*) }
    .data : { *(.data .data.*) }

    /* objcopy doesn't store .bss, so kernel_entry zeroes it. */
    .bss : {
        __bss_start = .;
        *(.bss .bss.*) *(COMMON)
        __bss_end = .;
    }

    ASSERT(kernel_entry == KERNEL_LOAD, "kernel entry must be at the load address")
}
