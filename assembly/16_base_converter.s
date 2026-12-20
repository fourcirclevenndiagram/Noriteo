# 부호 없는 64비트 정수를 2진수, 8진수, 16진수로 바꾼다.
# 빌드  gcc assembly/16_base_converter.s -o demo
# 실행  ./demo [정수]   0~18446744073709551615 사이의 10진수, 기본값 2026
.intel_syntax noprefix

.section .rodata
digits:
    .ascii "0123456789ABCDEF"
decimal:
    .asciz "Decimal       %lu\n"
binary:
    .asciz "Binary        0b%s\n"
octal:
    .asciz "Octal         0o%s\n"
hexadecimal:
    .asciz "Hexadecimal   0x%s\n"
bits:
    .asciz "Binary digits %u\nSet bits      %u\n"
usage:
    .asciz "Usage: %s [NUMBER]  (decimal digits, 0..18446744073709551615)\n"

.text
.globl main
.type main, @function
main:
    push rbx
    # 최장 출력은 이진수 64자리와 끝의 NUL 문자다. 호출 시 16바이트 정렬을 유지한다.
    sub rsp, 80
    mov ebx, 2026
    cmp edi, 1
    je .Ldisplay
    cmp edi, 2
    jne .Lusage
    mov rdi, [rsi + 8]
    call parse_u64
    jc .Lusage
    mov rbx, rax

.Ldisplay:
    lea rdi, [rip + decimal]
    mov rsi, rbx
    xor eax, eax
    call printf@PLT

    mov rdi, rbx
    lea rsi, [rsp + 64]
    mov ecx, 1
    call format_digits
    mov rsi, rax
    lea rdi, [rip + binary]
    xor eax, eax
    call printf@PLT

    mov rdi, rbx
    lea rsi, [rsp + 64]
    mov ecx, 3
    call format_digits
    mov rsi, rax
    lea rdi, [rip + octal]
    xor eax, eax
    call printf@PLT

    mov rdi, rbx
    lea rsi, [rsp + 64]
    mov ecx, 4
    call format_digits
    mov rsi, rax
    lea rdi, [rip + hexadecimal]
    xor eax, eax
    call printf@PLT

    # 매번 최하위 비트를 캐리에 옮겨 1의 개수를 센다. 0도 한 자리로 표시한다.
    xor esi, esi
    xor edx, edx
.Lcount:
    inc esi
    shr rbx, 1
    adc edx, 0
    test rbx, rbx
    jnz .Lcount
    lea rdi, [rip + bits]
    xor eax, eax
    call printf@PLT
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
    add rsp, 80
    pop rbx
    ret
.size main, .-main

# rdi에서 10진수를 읽는다. 결과는 rax, 빈 문자열이나 범위 오류는 CF=1이다.
# 호출자가 오류 메시지에 쓸 argv 포인터(rsi)는 그대로 둔다.
.type parse_u64, @function
parse_u64:
    cmp byte ptr [rdi], 0
    je .Linvalid
    xor eax, eax
    mov r8d, 10
.Lread:
    movzx ecx, byte ptr [rdi]
    sub ecx, '0'
    cmp ecx, 9
    ja .Linvalid
    mul r8                         # 곱의 상위 64비트가 0이 아니면 CF가 설정된다.
    jc .Linvalid
    add rax, rcx
    jc .Linvalid
    inc rdi
    cmp byte ptr [rdi], 0
    jne .Lread
    clc
    ret
.Linvalid:
    stc
    ret
.size parse_u64, .-parse_u64

# rdi에 값, rsi에 끝 문자 위치, cl에 한 자리의 비트 수를 받는다.
# 낮은 자리부터 거꾸로 기록하고 rax로 첫 글자의 주소를 돌려준다.
.type format_digits, @function
format_digits:
    lea r8, [rip + digits]
    mov r9d, 1
    shl r9d, cl
    dec r9d                        # 2진수는 1, 8진수는 7, 16진수는 15
    mov rax, rsi
    mov byte ptr [rax], 0
.Lextract:
    mov edx, edi
    and edx, r9d
    mov dl, [r8 + rdx]
    dec rax
    mov [rax], dl
    shr rdi, cl
    jnz .Lextract
    ret
.size format_digits, .-format_digits

.section .note.GNU-stack,"",@progbits
