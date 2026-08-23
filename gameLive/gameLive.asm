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

%macro CheckTile 0;ИСПОЛЬЗУЕТ ESI и ECX 
%endmacro

section .bss
    timestamp resd 1 ;Хранение временного сида для случайной генерации поля

section .data 
    pole times 210 db 0 ;Cамо поле
    poleLength equ $ - pole ;Длина поля, нужно для системного вызова write

    buffer_pole times 210 db 0
    buffer_or_not db 1 ;флаг, обозначающий, использовать ли при записи следующего такта буффер или основное поле 0 - буффер

    changeCursor db 0x1B,  '[',  'H'   
    len_change equ $ - changeCursor

    delete db 0x1B, '[', 'J'
    len_delete equ $ - delete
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

    kernel_call 4, 1, pole, poleLength

deletePole:
    kernel_call 4, 1, changeCursor, len_change
    kernel_call 4, 1, delete, len_delete

_exit:
    ;Вызываем системный вызов exit и благополучно выходим из программы
    kernel_call 1, 0
