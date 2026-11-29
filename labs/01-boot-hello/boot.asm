; A BIOS boot sector that prints a greeting on COM1.
bits 16
org 0x7c00

COM1 equ 0x3f8

    cli
    jmp 0x0000:start     ; BIOS entry may use a different segment:offset pair.

start:
    xor ax, ax
    mov ds, ax
    mov ss, ax
    mov sp, 0x7c00       ; Stack grows down, away from the boot sector.
    cld                  ; LODSB advances through the message.

    mov dx, COM1 + 3
    mov al, 0x03         ; 8 data bits, no parity, 1 stop bit; DLAB clear.
    out dx, al
    mov dx, COM1 + 1
    xor al, al
    out dx, al           ; Disable UART interrupts; we'll poll instead.
    mov dx, COM1 + 2
    out dx, al           ; Disable the FIFO.

    mov dx, COM1 + 3
    mov al, 0x83         ; Set DLAB to access the baud-rate divisor.
    out dx, al
    mov dx, COM1
    mov al, 1
    out dx, al           ; Divisor low byte: 1 (115200 baud).
    inc dx
    xor al, al
    out dx, al           ; Divisor high byte: 0.
    mov dx, COM1 + 3
    mov al, 0x03         ; Clear DLAB to restore normal port access.
    out dx, al
    mov dx, COM1 + 4
    out dx, al           ; Assert DTR and RTS; leave loopback off.

    mov si, greeting
.next_byte:
    lodsb
    test al, al
    jz .halt
    mov ah, al           ; Save the byte while reading UART status into AL.
    mov dx, COM1 + 5
.wait_for_uart:
    in al, dx
    test al, 0x20        ; Is the transmit holding register empty?
    jz .wait_for_uart
    mov dx, COM1
    mov al, ah
    out dx, al
    jmp .next_byte

.halt:
    hlt                  ; An interrupt can bring us out of the halt state,
    jmp .halt            ; so jump back there, just in case.

; start snippet greeting
greeting: db 13, 10, 'boot: hello', 13, 10, 0
; end snippet greeting

; start snippet signature
times 510 - ($ - $$) db 0
dw 0xaa55                ; BIOS boot signature (55 aa on disk).
; end snippet signature

