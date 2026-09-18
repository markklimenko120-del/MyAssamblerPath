%macro lcg_generator 1 ;Портит регистры EAX, EBX, EDI!
    mov eax, [%1]
    mov ebx, 1103515245
    mul ebx
    add eax, 12345
    mov [%1], eax
    shr eax, 24
    and eax, 1
    jnz %%zero
    mov byte [esi], 42
    jmp %%exit

    %%zero:
        mov byte [esi], 45

    %%exit:
%endmacro

%macro kernel_call 1-*
    mov eax, %1
    %if %0 > 1
        mov ebx, %2
            %if %0 > 2
                mov ecx, %3
                    %if %0 > 3
                        mov edx, %4
                            %if %0 > 4
                                push esi
                                mov esi, %5
                                    %if %0 > 5
                                        mov edi, %6
                                            %if %0 > 6
                                                mov ebp, %7
                                            %endif
                                    %endif
                            %endif
                    %endif
            %endif
    %endif
    int 0x80
    %if %0 > 4
        pop esi
    %endif
%endmacro

;ESI - указатель на составляемое поле
;EDI - указатель на прошлое поле
%macro CheckTile 1;ИСПОЛЬЗУЕТ EAX, ESI и EDI
    ;Tilecounter обнуляется
    mov byte [%1], 0

    .start:
    ;Проверка, является ли символ - переводом строки
        cmp [edi], 10
        je .skip

    .checkCount1:
        cmp eax, 22
        jb .checkCount2

    .check1:
        cmp [edi - 22], 42
        jnz .check2

    .live1:
        inc byte [%1]
    
    .checkCount2:
        cmp eax, 21
        jb .checkCount3

    .check2:
        cmp [edi - 21], 42
        jnz .check3
    
    .live2:
        inc byte [%1]
    
    .checkCount3:
        cmp eax, 20
        jb .checkCount4

    .check3:
        cmp [edi - 20], 42
        jnz .check4
    
    .live3:
        inc byte [%1]
    
    .checkCount4:
        cmp eax, 1
        jb .checkCount5

    .check4:
        cmp [edi - 1], 42
        jnz .check5
    
    .live4:
        inc byte [%1]
    
    .checkCount5:
        cmp eax, 210
        ja .checkCount6

    .check5:
        cmp [edi + 1], 42
        jnz .check6
    
    .live5:
        inc byte [%1]
    
    .checkCount6:
        cmp eax, 188
        ja .checkCount7

    .check6:
        cmp [edi + 22], 42
        jnz .check7
    
    .live6:
        inc byte [%1]
    
    .checkCount7:
        cmp eax, 189
        ja .checkCount8

    .check7:
        cmp [edi + 21], 42
        jnz .check8
    
    .live7:
        inc byte [%1]
    
    .checkCount8:
        cmp eax, 190
        ja .allcheck

    .check8:
        cmp [edi + 20], 42
        jnz .allcheck
    
    .live8:
        inc byte [%1]
    
    .allcheck:
        cmp byte [%1], 3 ;ВОт тут короче нужно поменять, сейчас условие выполняется если tilecounter > 3, а мне нужно еще условие на равенство 3
        jg .sterben
        
        cmp byte [%1], 2
        jl .sterben

        jmp .chiv

    .skip:
        mov [esi], 10
        jmp .by
    
    .sterben:
        cmp [edi], 45
        je .allive
        mov [esi], 45
        jmp .by
    
    .allive:
        mov [esi], 45
        cmp byte [%1], 3
        jnz .by
        mov [esi], 42
        jmp .by
    
    .chiv:
        mov [esi], 42
        jmp .by
    .by:

%endmacro

section .bss
    timestamp resd 1 ;Хранение временного сида для случайной генерации поля
    tilecounter resb 1 ;Хранение количества соседей клетки

    pole resb 210 ;Cамо поле, печатается если buffer_or_not 0
    buffer_pole resb 210 ; Буфферное поле, печатается если buffer_or_not 1

    buffer_or_not resb 1 ;Если 0 - основное поле, если 1 - буфферное поле

section .data 
    align 4
    changeCursor db 0x1B,  '[', '10',  'F'   
    len_change equ $ - changeCursor
    
    align 4
    delete db 0x1B, '[', 'J'
    len_delete equ $ - delete

    align 4
    timeval:
        tv_sec dd 0
        tb_nanosec dd 0

section .text
    global _start

_start:


_getTimestamp:
    ;Вызываем системный вызов time и получаем текущее время для сида
    kernel_call 13, 0
    mov [timestamp], eax


_startPole:
    mov esi, pole
    %assign counter 0
    %rep 210
        %if (counter % 21) 
            lcg_generator timestamp
            inc esi
        %else
            mov [esi], 10
            inc esi
        %endif
    %assign counter counter + 1
    %endrep

    kernel_call 4, 1, pole, 210

sleep:
    mov dword [tv_sec], 4
    mov dword [tb_nanosec], 0
    kernel_call 162, timeval, 0

deletePole:
    kernel_call 4, 1, changeCursor, len_change
    kernel_call 4, 1, delete, len_delete

NewTack:
    ;1 - Должен занести в буффер buffer_or_not 1
    ;2 - Должен проверять все 210 байт, кроме переводов строки, начиная с edi

    mov [buffer_or_not], 1

    mov edi, pole
    add edi, 210

    mov esi, buffer_pole
    add esi, 210

    mov ecx, 210
    mov eax, 210
    
loop_generationNewTack:
    CheckTile tilecounter
    dec eax
    dec edi
    dec esi
    dec ecx
    jnz loop_generationNewTack

    kernel_call 4, 1, buffer_pole, 210




_exit:
    ;Вызываем системный вызов exit и благополучно выходим из программы
    kernel_call 1, 0
