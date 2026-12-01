; Stage 2: load the kernel, enter 32-bit protected mode, and call C.
section .text.entry progbits alloc exec nowrite align=8
bits 16

global stage2_entry
global stage2_serial_puts
global stage2_enter_kernel
extern stage2_main

COM1 equ 0x3f8

; start snippet layout-checks
KERNEL_LBA equ 1 + STAGE2_SECTORS   ; The kernel starts right after stage 2.
READ_CHUNK equ 64                   ; Sectors per INT 13h request (32 KB).

%if STAGE2_LOAD + STAGE2_SECTORS * 512 > KERNEL_BUFFER
%error "stage 2 would overlap the kernel buffer"
%endif
%if KERNEL_BUFFER % 0x10000 != 0
%error "the kernel buffer must start on a 64 KB boundary"
%endif
%if KERNEL_BUFFER + KERNEL_SECTORS * 512 > 0x9fc00
%error "the kernel buffer would run past usable low memory"
%endif
; end snippet layout-checks

; start snippet entry
; The linker places stage2_entry at 0x8000, where stage 1 loads and jumps.
; Stage 1 has already configured COM1 and set up the real-mode stack.
stage2_entry:
    xor ax, ax
    mov ds, ax              ; Address data from segment zero, like the code.
    mov [boot_drive], dl    ; Stage 1 passes the BIOS drive number in DL.
    cld                     ; LODSB advances through each message.
    mov si, greeting
    call serial_puts
; end snippet entry

; start snippet read-kernel
; Read KERNEL_SECTORS sectors from KERNEL_LBA into the buffer at
; KERNEL_BUFFER, one chunk at a time. Each chunk starts at offset zero in
; its own segment, so no request crosses a 64 KB boundary.
read_kernel:
    mov ax, [sectors_left]
    cmp ax, READ_CHUNK
    jbe .count_ok
    mov ax, READ_CHUNK
.count_ok:
    mov [kernel_packet.count], ax

    mov dl, [boot_drive]
    mov si, kernel_packet   ; DS:SI points to the disk address packet.
    mov ah, 0x42            ; INT 13h extended read.
    push ds
    int 0x13
    pop ds                  ; Restore DS without changing the carry flag.
    jc fail_read            ; The BIOS sets carry if the read fails.

    mov ax, [kernel_packet.count]
    sub [sectors_left], ax
    add [kernel_packet.lba], ax     ; Next chunk starts after this one on disk...
    adc word [kernel_packet.lba + 2], 0
    shl ax, 5                       ; ...and in memory: 512 bytes = 32 paragraphs.
    add [kernel_packet.segment], ax
    cmp word [sectors_left], 0
    jne read_kernel
; end snippet read-kernel

; start snippet a20
; With A20 off, address bit 20 is forced to zero and 0x100500 aliases
; 0x000500. Check, and if needed set the "fast A20" bit in port 0x92.
    call a20_check
    jnz a20_done
    in al, 0x92
    or al, 0x02             ; Bit 1 enables A20.
    and al, 0xfe            ; Bit 0 resets the CPU; never set it.
    out 0x92, al
    call a20_check
    jz fail_a20
a20_done:
; end snippet a20

; start snippet switch
    cli                     ; BIOS work is done; no protected-mode IDT yet.
    lgdt [gdtr]
    mov eax, cr0
    or eax, 1               ; Set PE (Protection Enable).
    mov cr0, eax
    jmp dword CODE_SEL:protected_entry
; end snippet switch

; start snippet a20-check
; Return with ZF clear if A20 is on, set if 0x100500 aliases 0x000500.
a20_check:
    push es
    mov ax, 0xffff
    mov es, ax                      ; ES:0x0510 is 0xffff0 + 0x0510 = 0x100500.
    mov byte [0x0500], 0x00
    mov byte [es:0x0510], 0xff
    cmp byte [0x0500], 0xff         ; Did the write to 0x100500 wrap around?
    pop es
    ret
; end snippet a20-check

fail_read:
    mov si, read_error
    jmp fail
fail_a20:
    mov si, a20_error
fail:
    cld
    call serial_puts
    cli
.halt:
    hlt
    jmp .halt

%include "serial.inc"

greeting: db 'stage 2: loading kernel', 13, 10, 0
read_error: db 'stage 2: kernel read failed', 13, 10, 0
a20_error: db 'stage 2: cannot enable A20', 13, 10, 0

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
    mov esp, 0x7c00         ; Stack grows down, away from both stages.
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
    push esi                ; ESI must survive the call.
    mov esi, [esp + 8]      ; Skip saved ESI and the return address.
    call serial_puts32
    pop esi
    ret
; end snippet c-serial

; start snippet enter-kernel
; void stage2_enter_kernel(uint32_t entry): hand the CPU to the kernel.
; The CPU is already in the state the kernel expects; only the registers
; named in the contract carry information.
stage2_enter_kernel:
    mov ecx, [esp + 4]      ; The kernel's entry address.
    mov eax, BOOT_MAGIC     ; "Our loader started you."
    xor ebx, ebx            ; No boot information yet.
    jmp ecx
; end snippet enter-kernel

; Assemble the same UART routine in 32-bit mode under a different name.
%define serial_puts serial_puts32
%include "serial.inc"
%undef serial_puts

section .data

boot_drive: db 0
sectors_left: dw KERNEL_SECTORS

; start snippet kernel-packet
align 4, db 0
kernel_packet:
    db 0x10, 0              ; Packet size (16 bytes) and reserved byte.
.count:
    dw 0                    ; Sectors in this request (filled in per chunk).
.offset:
    dw 0                    ; Destination offset: always zero...
.segment:
    dw KERNEL_BUFFER >> 4   ; ...in a segment that advances with each chunk.
.lba:
    dq KERNEL_LBA           ; Disk location of the next chunk.
; end snippet kernel-packet
