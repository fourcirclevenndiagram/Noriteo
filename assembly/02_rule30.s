# 한 칸에서 출발해 자라는 1차원 셀룰러 오토마톤을 그린다.
# gcc assembly/02_rule30.s -o demo
# ./demo 또는 ./demo 90  (규칙 번호 0~255)
.intel_syntax noprefix
.equ WIDTH, 73
.equ ROWS, 37

.section .rodata
heading:
    .asciz "Rule %u  |  %u cells  |  outside cells are always off\n"
line_fmt:
    .asciz "%2u |%s|\n"
total_fmt:
    .asciz "Active cells across %u generations: %u / %u\n"
usage:
    .asciz "Usage: %s [rule from 0 to 255]\n"
symbols:
    .ascii " #"

.section .bss
# 양쪽 끝의 여분 한 칸은 항상 0이다. 출력 문자열은 따로 채운다.
board_a:
    .skip WIDTH + 2
board_b:
    .skip WIDTH + 2
line:
    .skip WIDTH + 1

.text
.globl main
.type main, @function
main:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, [rsi]
    mov r14d, 30
    cmp edi, 1
    je .Lstart
    cmp edi, 2
    jne .Lusage
    mov rdi, [rsi + 8]
    call parse_rule
    test eax, eax
    js .Lusage
    mov r14d, eax
.Lstart:
    lea rdi, heading[rip]
    mov esi, r14d
    mov edx, WIDTH
    xor eax, eax
    call printf@PLT
    lea r12, board_a+1[rip]
    lea r13, board_b+1[rip]
    mov byte ptr [r12 + WIDTH / 2], 1
    xor r15d, r15d
    xor ebx, ebx
.Lgeneration:
    lea rdi, line[rip]
    lea rsi, symbols[rip]
    xor ecx, ecx
.Lrender:
    movzx eax, byte ptr [r12 + rcx]
    add ebx, eax
    mov al, [rsi + rax]
    mov [rdi + rcx], al
    inc ecx
    cmp ecx, WIDTH
    jb .Lrender
    mov rdx, rdi
    mov esi, r15d
    lea rdi, line_fmt[rip]
    xor eax, eax
    call printf@PLT
    inc r15d
    cmp r15d, ROWS
    je .Lsummary

    # 왼쪽, 가운데, 오른쪽 세 비트를 합쳐 0~7 사이의 번호를 만든다.
    xor ecx, ecx
.Lstep:
    movzx eax, byte ptr [r12 + rcx - 1]
    movzx edx, byte ptr [r12 + rcx]
    lea eax, [rdx + rax * 2]
    movzx edx, byte ptr [r12 + rcx + 1]
    lea eax, [rdx + rax * 2]
    # 규칙 번호에서 해당 비트를 읽는다. 30의 경우 00011110이다.
    bt r14d, eax
    setc byte ptr [r13 + rcx]
    inc ecx
    cmp ecx, WIDTH
    jb .Lstep
    xchg r12, r13
    jmp .Lgeneration
.Lsummary:
    lea rdi, total_fmt[rip]
    mov esi, ROWS
    mov edx, ebx
    mov ecx, WIDTH * ROWS
    xor eax, eax
    call printf@PLT
    xor eax, eax
    jmp .Ldone
.Lusage:
    mov rdx, rbx
    lea rsi, usage[rip]
    mov edi, 2
    xor eax, eax
    call dprintf@PLT
    mov eax, 2
.Ldone:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
.size main, . - main

# rdi의 십진 문자열을 읽고 잘못된 입력이면 -1을 반환한다.
# 정수 변환 도중에도 매 자리에서 상한을 검사한다.
.type parse_rule, @function
parse_rule:
    xor eax, eax
    cmp byte ptr [rdi], 0
    je .Linvalid
.Ldigit:
    movzx edx, byte ptr [rdi]
    sub edx, '0'
    cmp edx, 9
    ja .Linvalid
    imul eax, eax, 10
    add eax, edx
    cmp eax, 255
    ja .Linvalid
    inc rdi
    cmp byte ptr [rdi], 0
    jne .Ldigit
    ret
.Linvalid:
    mov eax, -1
    ret
.size parse_rule, . - parse_rule
.section .note.GNU-stack,"",@progbits
