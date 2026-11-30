; vim: set ft=nasm:

; Print the zero-terminated string at DS:SI (16-bit) or DS:ESI (32-bit).
serial_puts:
.next_byte:
    lodsb
    test al, al
    jz .done
    mov ah, al              ; Hold the character while polling the UART.
    mov dx, COM1 + 5
.wait_for_uart:
    in al, dx
    test al, 0x20           ; Is the transmit holding register empty?
    jz .wait_for_uart
    mov dx, COM1
    mov al, ah
    out dx, al
    jmp .next_byte
.done:
    ret
