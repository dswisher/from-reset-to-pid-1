
section .text
global _start
; start snippet example
_start:
    xor eax, eax        ; clear accumulator (sum = 0)
    mov ecx, 10         ; set loop counter to 10
; end snippet example
sum_loop:
    add eax, ecx        ; add current counter to sum
    dec ecx             ; decrement counter
    jnz sum_loop        ; repeat until ecx reaches 0
    ret
