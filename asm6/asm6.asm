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

;Закладка из gameLive
_newTakt:
    mov ecx, 210
    %if (buffer_or_not)
        mov esi, pole
    %else
        mov esi, buffer_pole
    %endif

loop:
    CheckTile 
    dec ecx
    jnz loop

newTackWrite:
    %if (buffer_or_not)
        kernel_call 4, 1, pole, poleLength
    %else
        kernel_call 4, 1, buffer_pole, poleLength


%%assign sosedi 0
        %if ([edi - 22] == 42)
            %assign sosedi sosedi + 1
        %endif

        %if ([edi - 21] == 42)
            %assign sosedi sosedi + 1
        %endif

        %if ([edi - 20] == 42)
            %assign sosedi sosedi + 1
        %endif

        %if ([edi - 1] == 42)
            %assign sosedi sosedi + 1
        %endif

        %if ([edi + 1] == 42)
            %assign sosedi sosedi + 1
        %endif

        %if ([edi + 22] == 42)
            %assign sosedi sosedi + 1
        %endif

        %if ([edi + 21] == 42)
            %assign sosedi sosedi + 1
        %endif

        %if ([edi + 20] == 42)
            %assign sosedi sosedi + 1
        %endif

        %if (sosedi > 3)
            mov [esi], 45
        %elif (sosedi < 2)
            mov [esi], 45
        %endif

    %if (buffer_or_not)
        mov esi, pole
        add esi, 210
    %else
        mov esi, buffer_pole
        add esi, 210
    %endif

;tb_nanosec

_newTakt:
    mov ecx, 210

    test byte [buffer_or_not], 0xFF

    jz .is_zero
    jnz .is_not_zero

    .is_zero:
        mov esi, buffer_pole
        add esi, 210
        jmp .next

    
    .is_not_zero:
        mov esi, pole
        add esi, 210

    .next:



loop:
  test byte [buffer_or_not], 0xFF

    jz .is_zero
    jnz .is_not_zero

    .is_zero:
        mov edi, pole
        add edi, ecx
        jmp .next

    
    .is_not_zero:
        mov edi, buffer_pole
        add edi, ecx

    .next:

    CheckTile tilecounter
    dec ecx
    dec esi
    jnz loop
    mov [buffer_or_not], 1

newTackWrite:
    test byte [buffer_or_not], 0xFF

    jz .is_zero
    jnz .is_not_zero

    .is_zero:
        kernel_call 4, 1, pole, poleLength
        jmp .next

    
    .is_not_zero:
        kernel_call 4, 1, buffer_pole, poleLength
    .next:

deletePole:
    kernel_call 4, 1, changeCursor, len_change
    kernel_call 4, 1, delete, len_delete

sleep:
    mov dword [tv_sec], 2
    mov dword [tb_nanosec], 0
    kernel_call 162, timeval, 0


_newTakt:
    mov ecx, 210

    test byte [buffer_or_not], 0xFF

    jz .is_zero
    jnz .is_not_zero

    .is_zero:
        mov esi, buffer_pole
        add esi, 210
        jmp .next

    
    .is_not_zero:
        mov esi, pole
        add esi, 210

    .next:



loop:
  test byte [buffer_or_not], 0xFF

    jz .is_zero
    jnz .is_not_zero

    .is_zero:
        mov edi, pole
        add edi, 195
        jmp .next

    
    .is_not_zero:
        mov edi, buffer_pole
        add edi, 195

    .next:

    CheckTile tilecounter
    dec ecx
    dec esi
    jnz loop
    mov [buffer_or_not], 1

newTackWrite:
    test byte [buffer_or_not], 0xFF

    jz .is_zero
    jnz .is_not_zero

    .is_zero:
        kernel_call 4, 1, pole, poleLength
        jmp .next

    
    .is_not_zero:
        kernel_call 4, 1, buffer_pole, poleLength
    .next:

    ;align 4
    
    ;poleLength equ $ - pole ;Длина поля, нужно для системного вызова write
    
    ;lign 4
    ;buffer_pole times 210 db 0
    ;buffer_or_not db 1 ;флаг, обозначающий, использовать ли при записи следующего такта буффер или основное поле 0 - буффер