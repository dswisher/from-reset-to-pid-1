; Stage 2: print in both real mode and 32-bit protected mode.
bits 16
org 0x8000

COM1 equ 0x3f8

; start snippet entry
; Stage 1 jumps to 0000:8000 with COM1 ready, DL holding the boot drive,
; and a stack growing down from 0000:7c00.
start:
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
    jmp dword CODE_SEL:protected_entry  ; Load CS and a 32-bit offset.
; end snippet switch

; Bring in the serial output code
%include "serial.inc"

; start snippet greeting
greeting: db 'stage 2: hello', 13, 10, 0
; end snippet greeting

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
    mov esp, 0x7c00          ; The stack grows down below the boot sector.

    mov esi, protected_greeting
    call serial_puts32
.halt:
    hlt
    jmp .halt
; end snippet protected-entry

; Assemble a 32-bit copy: LODSB uses ESI and RET pops a 32-bit address.
%define serial_puts serial_puts32
%include "serial.inc"
%undef serial_puts

; start snippet protected-greeting
protected_greeting: db 'stage 2 (32-bit protected mode): hello', 13, 10, 0
; end snippet protected-greeting

; Stage 1 reads exactly one sector. NASM rejects a negative padding count.
times 512 - ($ - $$) db 0
