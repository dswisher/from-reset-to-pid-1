; Stage 2: switch to 32-bit protected mode and call freestanding C.
section .text.entry progbits alloc exec nowrite align=8
bits 16

global stage2_entry
global stage2_serial_puts
extern stage2_main

COM1 equ 0x3f8

; start snippet entry
; The linker places stage2_entry at 0x8000, where stage 1 loads and jumps.
; Stage 1 has already configured COM1 and set up the real-mode stack.
stage2_entry:
    xor ax, ax
    mov ds, ax              ; Address data from segment zero, like the code.
    cld                     ; LODSB advances through the greeting.
    mov si, greeting
    call serial_puts
; end snippet entry

; start snippet switch
    cli                     ; BIOS work is done; no protected-mode IDT yet.
    lgdt [gdtr]
    mov eax, cr0
    or eax, 1               ; Set PE (Protection Enable).
    mov cr0, eax
    jmp dword CODE_SEL:protected_entry
; end snippet switch

%include "serial.inc"

greeting: db 'stage 2: hello', 13, 10, 0

; start snippet gdt
align 8, db 0
gdt:
    dq 0                    ; Null descriptor (selector zero).
gdt_code:
    dq 0x00cf9a000000ffff   ; 32-bit executable/readable code.
gdt_data:
    dq 0x00cf92000000ffff   ; Writable data and stack.
gdt_end:

CODE_SEL equ gdt_code - gdt
DATA_SEL equ gdt_data - gdt

gdtr:
    dw gdt_end - gdt - 1    ; Table size in bytes minus one.
    dd gdt                  ; Linear address (DS is still zero at LGDT).
; end snippet gdt

; start snippet protected-entry
bits 32
protected_entry:
    mov ax, DATA_SEL
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov esp, 0x7c00          ; Stack grows down, away from both stages.
    cld                     ; The C calling convention requires DF clear.

    ; ESP is 16-byte aligned before CALL pushes the 4-byte return address.
    call stage2_main
.halt:
    hlt
    jmp .halt
; end snippet protected-entry

; start snippet c-serial
; Adapt the C calling convention to serial_puts32, which reads from DS:ESI.
stage2_serial_puts:
    push esi                 ; ESI must survive the call.
    mov esi, [esp + 8]        ; Skip saved ESI and the return address.
    call serial_puts32
    pop esi
    ret
; end snippet c-serial

; Assemble the same UART routine in 32-bit mode under a different name.
%define serial_puts serial_puts32
%include "serial.inc"
%undef serial_puts
