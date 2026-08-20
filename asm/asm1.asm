section .text
    global _start

_start:
            mov eax, 15
            mov ebx, 27
            add eax, ebx
            sub eax, 10

            mov ebx, eax
            mov eax, 1
            int 0x80