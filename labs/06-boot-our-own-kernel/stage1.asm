; BIOS boot sector: load stage 2 from disk and jump to it.
bits 16
org 0x7c00

COM1 equ 0x3f8

%if STAGE2_SECTORS > 127
%error "stage 1 reads stage 2 in one INT 13h request of at most 127 sectors"
%endif

; start snippet init
    cli
    jmp 0x0000:start        ; Normalize CS:IP regardless of the BIOS entry address.

start:
    xor ax, ax
    mov ds, ax              ; Labels are offsets from segment zero.
    mov ss, ax
    mov sp, 0x7c00          ; The stack grows down, away from both stages.
    mov [boot_drive], dl    ; Save the BIOS drive number before using DX for COM1.
    sti                     ; The BIOS disk routine can use hardware interrupts.
    cld                     ; LODSB advances through each message.
; end snippet init

    call serial_init
    mov si, greeting
    call serial_puts

; start snippet load
    mov dl, [boot_drive]
    mov si, disk_packet     ; DS:SI points to the BIOS disk address packet.
    mov ah, 0x42            ; INT 13h extended read on the QEMU hard disk.
    push ds
    int 0x13
    pop ds                  ; Restore DS without changing the carry flag.
    jc .read_failed         ; The BIOS sets carry if the read fails.

    mov dl, [boot_drive]    ; Pass the BIOS drive number on to stage 2.
    jmp 0x0000:STAGE2_LOAD  ; Start executing at guest address 0x8000.
; end snippet load

.read_failed:
    cld
    mov si, read_error
    call serial_puts
    cli
.halt:
    hlt
    jmp .halt

serial_init:
    mov dx, COM1 + 3
    mov al, 0x03            ; 8 data bits, no parity, 1 stop bit; DLAB clear.
    out dx, al
    mov dx, COM1 + 1
    xor al, al
    out dx, al              ; Disable UART interrupts; we'll poll instead.
    mov dx, COM1 + 2
    out dx, al              ; Disable the FIFO.

    mov dx, COM1 + 3
    mov al, 0x83            ; Set DLAB to access the baud-rate divisor.
    out dx, al
    mov dx, COM1
    mov al, 1
    out dx, al              ; Divisor low byte: 1 (115200 baud).
    inc dx
    xor al, al
    out dx, al              ; Divisor high byte: 0.
    mov dx, COM1 + 3
    mov al, 0x03
    out dx, al              ; Clear DLAB to restore normal port access.
    mov dx, COM1 + 4
    out dx, al              ; Assert DTR and RTS.
    ret

; Bring in the serial output code
%include "serial.inc"

boot_drive: db 0
greeting: db 13, 10, 'stage 1 (real mode): loading stage 2', 13, 10, 0
read_error: db 'stage 1: disk read failed', 13, 10, 0

; start snippet disk-packet
align 4, db 0
disk_packet:
    db 0x10, 0              ; Packet size (16 bytes) and reserved byte.
    dw STAGE2_SECTORS       ; Number of 512-byte sectors (set by the Makefile).
    dw STAGE2_LOAD, 0x0000  ; Destination offset, then segment: 0000:8000.
    dq 1                    ; Start at LBA 1, the second sector on disk.
; end snippet disk-packet

; start snippet signature
times 510 - ($ - $$) db 0
dw 0xaa55                   ; BIOS boot signature (55 aa on disk).
; end snippet signature
