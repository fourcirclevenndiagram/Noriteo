# 표준 입력의 영문자를 대소문자 구별 없이 집계해 막대그래프로 그린다.
# gcc assembly/11_letter_chart.s -o demo
# printf 'Banana bread!' | ./demo
# 비율의 분모는 ASCII 영문자 수다. 가장 긴 막대는 40칸이다.

.intel_syntax noprefix
.equ LETTERS, 26
.equ BLOCK_SIZE, 4096
.equ BAR_WIDTH, 40

.section .rodata
title:
    .asciz "ASCII letters: %lu   Peak count: %lu\n"
row_fmt:
    .asciz "%c %10lu  %3lu.%02lu%%  %.*s\n"
bar:
    .fill BAR_WIDTH, 1, '#'
    .byte 0
empty:
    .asciz "No ASCII letters found."
read_error:
    .asciz "letter_chart: failed to read stdin\n"
write_error:
    .asciz "letter_chart: failed to write stdout\n"

.section .bss
.balign 16
counts:
    .skip LETTERS * 8
buffer:
    .skip BLOCK_SIZE

.section .text
.globl main
.type main, @function
main:
    push rbx
    push r12
    push r13
    push r14
    push r15
    lea rbx, [rip + counts]
    xor r12d, r12d                 # 전체 영문자 수
    xor r13d, r13d                 # 가장 많은 글자의 출현 수

.Lread:
    lea rdi, [rip + buffer]
    mov esi, 1
    mov edx, BLOCK_SIZE
    mov rcx, [rip + stdin]
    call fread@PLT
    test rax, rax
    jz .Lend
    lea rdi, [rip + buffer]
    lea rsi, [rdi + rax]
.Lcount:
    movzx eax, byte ptr [rdi]
    inc rdi
    # ASCII 영문자의 대문자와 소문자는 5번 비트만 다르다.
    or eax, 32
    sub eax, 'a'
    cmp eax, LETTERS
    jae .Lnext
    inc r12
    mov rcx, [rbx + rax * 8]
    inc rcx
    mov [rbx + rax * 8], rcx
    cmp r13, rcx
    cmovb r13, rcx
.Lnext:
    cmp rdi, rsi
    jb .Lcount
    jmp .Lread

.Lend:
    mov rdi, [rip + stdin]
    call ferror@PLT
    test eax, eax
    jnz .Lread_failed
    test r12, r12
    jz .Lempty
    lea rdi, [rip + title]
    mov rsi, r12
    mov rdx, r13
    xor eax, eax
    call printf@PLT
    test eax, eax
    js .Lwrite_failed

    xor r14d, r14d
.Lrow:
    mov r15, [rbx + r14 * 8]
    # 128비트 곱을 사용해 큰 빈도에서도 중간 계산의 넘침을 막는다.
    # 길이는 올림하여 한 번만 등장한 문자도 막대가 보이게 한다.
    mov eax, BAR_WIDTH
    mul r15
    div r13
    xor r9d, r9d
    test rdx, rdx
    setne r9b
    add r9d, eax

    # 전체 출현 수의 절반을 더해 백분율을 소수점 두 자리로 반올림한다.
    mov eax, 10000
    mul r15
    mov rcx, r12
    shr rcx, 1
    add rax, rcx
    adc rdx, 0
    div r12
    xor edx, edx
    mov ecx, 100
    div rcx
    mov rcx, rax
    mov r8, rdx

    # 일곱 번째 인수인 막대 문자열은 스택에 전달한다.
    sub rsp, 16
    lea rax, [rip + bar]
    mov [rsp], rax
    lea rdi, [rip + row_fmt]
    lea esi, [r14 + 'A']
    mov rdx, r15
    xor eax, eax
    call printf@PLT
    add rsp, 16
    test eax, eax
    js .Lwrite_failed
    inc r14d
    cmp r14d, LETTERS
    jb .Lrow
    jmp .Lflush

.Lempty:
    lea rdi, [rip + empty]
    call puts@PLT
    test eax, eax
    js .Lwrite_failed
.Lflush:
    mov rdi, [rip + stdout]
    call fflush@PLT
    test eax, eax
    jz .Lreturn
.Lwrite_failed:
    lea rdi, [rip + write_error]
    jmp .Lreport
.Lread_failed:
    lea rdi, [rip + read_error]
.Lreport:
    mov rsi, [rip + stderr]
    call fputs@PLT
    mov eax, 2
.Lreturn:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
.size main, .-main

.section .note.GNU-stack,"",@progbits
