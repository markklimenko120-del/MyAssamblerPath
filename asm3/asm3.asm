section .text
    global _start

_start:
            mov eax, 23
            mov ebx, 82

            cmp eax, ebx

            jg .bigger

            mov ecx, ebx
            jmp .exit

.bigger:
            mov ecx, eax

.exit:
            mov ebx, ecx
            mov eax, 1
            int 0x80
