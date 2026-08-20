%macro lcg_generator 2 ;Портит регистры EAX, EBX, EDI!
    mov eax, [%1]
    mov ebx, 1103515245
    mul ebx
    add eax, 12345
    mov [%1], eax
    shr eax, 24
    and eax, 1
    mov edi, [%2]
    jnz %%zero
    mov byte [edi], 42
    jmp %%exit

    %%zero:
        mov byte [edi], 45

    %%exit:
%endmacro

%macro newLine 1 
    mov edi, [%1]
    mov [edi], 10
%endmacro

section .bss
    currentAdress resd 1 ;Под адрес метки pole, нужно в цикле создания и пересборки поля
    timestamp resd 1 ;Хранение временного сида для случайной генерации поля

section .data 
    pole times 210 db 0 ;Cамо поле
    poleLength equ $ - pole ;Длина поля, нужно для системного вызова write

section .text
    global _start

_start:


_getTimestamp:
    ;Вызываем системный вызов time и получаем текущее время для сида
    mov eax, 13 
    xor ebx, ebx
    int 0x80
    mov [timestamp], eax


_startPole:
    mov eax, pole
    mov [currentAdress], eax
    %assign counter 0
    %rep 210
        %if (counter % 21) 
            lcg_generator timestamp, currentAdress
            inc [currentAdress]
        %else
            newLine currentAdress
            inc [currentAdress]
        %endif
    %assign counter counter + 1
    %endrep

_write:
    mov eax, 4
    mov ebx, 1
    mov ecx, pole
    mov edx, poleLength
    int 0x80

_exit:
    ;Вызываем системный вызов exit и благополучно выходим из программы
    mov eax, 1
    xor ebx, ebx
    int 0x80
