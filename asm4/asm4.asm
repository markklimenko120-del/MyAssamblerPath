section .data 
    mpg db "Hello World!", 0xA
    mpg_len equ $ - mpg

section .text
    global _start

_start:
    mov eax, 4
    mov ebx, 1
    mov ecx, mpg
    mov edx, mpg_len
    int 0x80

    mov eax, 1
    mov ebx, 0
    int 0x80