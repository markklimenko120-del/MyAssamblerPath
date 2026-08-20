section .data
    danger db 99
    tst db "raar", 0
    test_len equ $ - tst

section .text
    global _start

_start:
    mov ebx, tst
    mov ecx, tst
    mov al, [ebx]
    add ecx, test_len
    sub ecx, 2
    mov ah, [ecx]

    mov edx, 1

    cmp al, ah
    je _next
    mov edx, 0
    jmp _exit

_next:
    cmp ebx,ecx
    jae _exit
    inc ebx
    dec ecx
    mov al, [ebx]
    mov ah, [ecx]

    cmp al,ah
    je _next
   
    mov edx, 0
    jmp _exit

_exit:
    xor ebx, ebx
    mov eax, 1
    int 0x80


;    mov eax, [%1]
    mov ebx, 11035152
    mul ebx
    add eax, 12345
    mov %1, eax
    shr eax, 24
    and eax, 1


_startPole:
    mov eax, pole
    mov [currentAdress], eax
    lcg_generator timestamp, currentAdress
    inc [currentAdress]

_getTimestamp:
    ;Вызываем системный вызов time и получаем текущее время для сида
    mov eax, 13 
    xor ebx, ebx
    int 0x80
    mov [timestamp], eax