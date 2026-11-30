ENTRY(stage2_entry)

SECTIONS
{
    /* The Makefile gives stage 1 and the linker the same load address. */
    . = STAGE2_LOAD;
    .text : { *(.text.entry) *(.text .text.*) }
    .rodata : { *(.rodata .rodata.*) }
    .data : { *(.data .data.*) }
    .bss : { *(.bss .bss.*) *(COMMON) }

    ASSERT(stage2_entry == STAGE2_LOAD, "stage 2 entry must be at the load address")
    ASSERT(SIZEOF(.bss) == 0, "stage 2 does not initialize .bss")
}
