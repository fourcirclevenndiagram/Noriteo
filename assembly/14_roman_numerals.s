# 10진수를 로마 숫자로 바꾸고 각 기호의 값이 더해지는 과정을 보여 준다.
# 빌드  gcc assembly/14_roman_numerals.s -o demo
# 실행  ./demo [정수]   1~3999 사이의 10진수, 기본값 1994
.intel_syntax noprefix

.section .rodata
# 큰 값부터 검사한다. 900을 500보다 앞에 두어 DCCCC 대신 CM을 선택한다.
values:
    .word 1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1
# 기호마다 두 바이트를 배정한다. 한 글자 기호의 둘째 바이트는 0이다.
symbols:
    .ascii "M\0", "CM", "D\0", "CD", "C\0", "XC", "L\0"
    .ascii "XL", "X\0", "IX", "V\0", "IV", "I\0"
equation:
    .asciz "%u = %s\n%u = "
term:
    .asciz "%u%s"
plus:
    .asciz " + "
newline:
    .asciz "\n"
usage:
    .asciz "Usage: %s [NUMBER]  (decimal digits, 1..3999)\n"

.text
.globl main
.type main, @function
main:
    push rbx
    push r12
    push r13
    # 가장 긴 표기는 3888의 MMMDCCCLXXXVIII이다.
    # 앞 16바이트에는 문자열을, 뒤 32바이트에는 각 항의 16비트 값을 둔다.
    sub rsp, 48
    mov ebx, 1994
    cmp edi, 1
    je .Lconvert
    cmp edi, 2
    jne .Lusage
    mov rdi, [rsi + 8]
    xor ebx, ebx
.Lread:
    movzx eax, byte ptr [rdi]
    test eax, eax
    jz .Lchecked
    sub eax, '0'
    cmp eax, 9
    ja .Lusage
    imul ebx, ebx, 10
    add ebx, eax
    cmp ebx, 3999
    ja .Lusage
    inc rdi
    jmp .Lread
.Lchecked:
    test ebx, ebx
    jz .Lusage

.Lconvert:
    mov edi, ebx
    mov rsi, rsp
    lea rdx, [rsp + 16]
    call to_roman
    mov r12d, eax

    lea rdi, [rip + equation]
    mov esi, ebx
    mov rdx, rsp
    mov ecx, ebx
    xor eax, eax
    call printf@PLT

    xor r13d, r13d
.Lsum:
    movzx esi, word ptr [rsp + 16 + r13*2]
    inc r13d
    lea rdx, [rip + plus]
    lea rax, [rip + newline]
    cmp r13d, r12d
    cmove rdx, rax
    lea rdi, [rip + term]
    xor eax, eax
    call printf@PLT
    cmp r13d, r12d
    jb .Lsum
    xor eax, eax
    jmp .Ldone

.Lusage:
    mov rdx, [rsi]
    mov rax, [rip + stderr@GOTPCREL]
    mov rdi, [rax]
    lea rsi, [rip + usage]
    xor eax, eax
    call fprintf@PLT
    mov eax, 2
.Ldone:
    add rsp, 48
    pop r13
    pop r12
    pop rbx
    ret
.size main, .-main

# edi에 남은 수, rsi에 출력 위치, rdx에 항 배열을 받는다.
# eax로 항 개수를 돌려준다. 기호 길이가 1 또는 2이므로 글자 수와 구분한다.
.type to_roman, @function
to_roman:
    lea r8, [rip + values]
    lea r9, [rip + symbols]
    xor eax, eax
    xor ecx, ecx
.Lcandidate:
    movzx r10d, word ptr [r8 + rcx*2]
    cmp edi, r10d
    jb .Lsmaller
    sub edi, r10d
    mov word ptr [rdx + rax*2], r10w
    inc eax
    movzx r11d, word ptr [r9 + rcx*2]
    mov [rsi], r11b
    inc rsi
    shr r11d, 8
    jz .Lremaining
    mov [rsi], r11b
    inc rsi
.Lremaining:
    test edi, edi
    jnz .Lcandidate
    mov byte ptr [rsi], 0
    ret
.Lsmaller:
    inc ecx
    jmp .Lcandidate
.size to_roman, .-to_roman

.section .note.GNU-stack,"",@progbits
