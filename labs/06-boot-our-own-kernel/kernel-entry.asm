; Kernel entry: set up a stack, zero .bss, and call C.
section .text.entry progbits alloc exec nowrite align=16
bits 32

global kernel_entry
extern kernel_main
extern __bss_start
extern __bss_end

STACK_SIZE equ 16384

; start snippet entry
; The linker places kernel_entry at KERNEL_LOAD, where stage 2 jumps.
; EAX holds the loader's magic value. Don't trust anything else yet.
kernel_entry:
    mov esp, stack_top      ; Our own stack, in .bss.
    mov esi, eax            ; Keep the magic value; REP STOSB needs EAX.
    cld

    mov edi, __bss_start    ; Zero .bss, including the stack we're on;
    mov ecx, __bss_end      ; nothing has been pushed yet.
    sub ecx, edi
    xor eax, eax
    rep stosb

    sub esp, 12             ; Keep ESP 16-byte aligned at the CALL:
    push esi                ; 12 bytes of padding plus the 4-byte argument.
    call kernel_main
.halt:
    cli
    hlt
    jmp .halt
; end snippet entry

section .bss
align 16
stack_bottom:
    resb STACK_SIZE
stack_top:
