# 그레고리력의 연도와 월을 받아 일요일부터 시작하는 달력을 그린다.
# 빌드  gcc assembly/13_month_calendar.s -o demo
# 실행  ./demo [연도 월]   연도 1~9999, 월 1~12, 기본값 2024년 2월
.intel_syntax noprefix

.section .rodata
months:
    .ascii "JanFebMarAprMayJunJulAugSepOctNovDec"
lengths:
    .byte 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31
title:
    .asciz "%.3s %04u\n Su Mo Tu We Th Fr Sa\n"
indent:
    .asciz "%*s"
empty:
    .asciz ""
day_format:
    .asciz "%3u"
usage:
    .asciz "Usage: %s [YEAR MONTH]  (YEAR 1..9999, MONTH 1..12)\n"

.text
.globl main
.type main, @function
main:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rsi
    mov r12d, 2024
    mov r13d, 2
    cmp edi, 1
    je .Ldate
    cmp edi, 3
    jne .Lusage
    mov rdi, [rbx + 8]
    mov esi, 9999
    call parse_positive
    test eax, eax
    jz .Lusage
    mov r12d, eax
    mov rdi, [rbx + 16]
    mov esi, 12
    call parse_positive
    test eax, eax
    jz .Lusage
    mov r13d, eax

.Ldate:
    dec r13d                        # 월은 내부에서 0부터 센다.
    lea rdi, [rip + title]
    lea rsi, [rip + months]
    imul eax, r13d, 3
    add rsi, rax
    mov edx, r12d
    xor eax, eax
    call printf@PLT

    # 1년 1월 1일은 월요일(1). 평년은 한 칸, 윤년은 두 칸씩 밀린다.
    # 전년도까지의 윤년 수는 y/4 - y/100 + y/400 이다.
    mov r14d, r12d
    lea eax, [r12 - 1]
    mov ecx, eax
    shr ecx, 2
    add r14d, ecx
    xor edx, edx
    mov ecx, 100
    div ecx
    sub r14d, eax
    shr eax, 2
    add r14d, eax

    # 올해 2월에 더할 하루를 계산한다. 1900년은 평년, 2000년은 윤년이다.
    xor r8d, r8d
    test r12d, 3
    jnz .Lmonths
    mov eax, r12d
    xor edx, edx
    div ecx
    test edx, edx
    jnz .Lleap
    test eax, 3
    jnz .Lmonths
.Lleap:
    inc r8d

.Lmonths:
    lea rsi, [rip + lengths]
    xor ecx, ecx
.Lsum:
    movzx r15d, byte ptr [rsi + rcx]
    cmp ecx, 1
    jne .Lcheck_month
    add r15d, r8d
.Lcheck_month:
    cmp ecx, r13d
    je .Lweekday
    add r14d, r15d
    inc ecx
    jmp .Lsum

.Lweekday:
    mov eax, r14d
    xor edx, edx
    mov ecx, 7
    div ecx
    mov r14d, edx
    imul esi, edx, 3
    lea rdi, [rip + indent]
    lea rdx, [rip + empty]
    xor eax, eax
    call printf@PLT

    mov ebx, 1
.Ldays:
    lea rdi, [rip + day_format]
    mov esi, ebx
    xor eax, eax
    call printf@PLT
    inc r14d
    cmp r14d, 7
    je .Lnewline
    cmp ebx, r15d
    jne .Lnext
.Lnewline:
    mov edi, 10
    call putchar@PLT
    xor r14d, r14d
.Lnext:
    inc ebx
    cmp ebx, r15d
    jbe .Ldays
    xor eax, eax
    jmp .Lreturn

.Lusage:
    mov rax, [rip + stderr@GOTPCREL]
    mov rdi, [rax]
    lea rsi, [rip + usage]
    mov rdx, [rbx]
    xor eax, eax
    call fprintf@PLT
    mov eax, 2
.Lreturn:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
.size main, .-main

# rdi는 입력 문자열, esi는 상한. 빈 문자열과 범위 밖의 값은 0을 반환한다.
.type parse_positive, @function
parse_positive:
    xor eax, eax
.Ldigit:
    movzx edx, byte ptr [rdi]
    test edx, edx
    jz .Lparsed
    sub edx, '0'
    cmp edx, 9
    ja .Linvalid
    imul eax, eax, 10
    add eax, edx
    cmp eax, esi
    ja .Linvalid
    inc rdi
    jmp .Ldigit
.Linvalid:
    xor eax, eax
.Lparsed:
    ret
.size parse_positive, .-parse_positive

.section .note.GNU-stack,"",@progbits
