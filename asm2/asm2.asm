section .text
    global _start

_start:
            mov eax, eax
            mov ecx, 15

.loop:
            add eax, ecx
            dec ecx
            jnz .loop

            mov ebx, eax
            mov eax, 1
            int 0x80