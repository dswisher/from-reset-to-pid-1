; Stage 2: print a greeting to show that the BIOS read and jump worked.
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

    cli
.halt:
    hlt
    jmp .halt
; end snippet entry

; Bring in the serial output code
%include "serial.inc"

; start snippet greeting
greeting: db 'stage 2: hello', 13, 10, 0
; end snippet greeting

; Stage 1 reads exactly one sector. NASM rejects a negative padding count.
times 512 - ($ - $$) db 0
