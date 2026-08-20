section .data
    msg db "Hello, Gentoo!", 0

section .text
    global _start

_start:
            mov ecx, 0 ;O-Counter
            mov ebx, msg  
            mov al, [ebx]
            jmp _checknull

_checknull:
            cmp al,0
            jne _checko
            jmp _exit

_checko:
            cmp al, 111
            je _addcounter
            jmp _loop


_addcounter:
            inc ecx


_loop:
            inc ebx
            mov al, [ebx]
            jmp _checknull

_exit:
            mov ebx, ecx
            mov eax, 1
            int 0x80