# 홀수만 저장하는 에라토스테네스의 체로 상한 이하의 소수를 구한다.
# 빌드  gcc assembly/15_prime_sieve.s -o demo
# 실행  ./demo [상한]   2~1000000 사이의 10진수, 기본값 100
.intel_syntax noprefix

.section .rodata
title:
    .asciz "Primes through %u\n"
cell:
    .asciz "%7u"
total:
    .asciz "Count = %u\n"
usage:
    .asciz "Usage: %s [LIMIT]  (decimal digits, 2..1000000)\n"
memory_error:
    .asciz "calloc"

.text
.globl main
.type main, @function
main:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov r12d, 100
    cmp edi, 1
    je .Lallocate
    cmp edi, 2
    jne .Lusage
    mov rdi, [rsi + 8]
    xor r12d, r12d
.Lparse:
    movzx eax, byte ptr [rdi]
    test eax, eax
    jz .Lcheck_limit
    sub eax, '0'
    cmp eax, 9
    ja .Lusage
    imul r12d, r12d, 10
    add r12d, eax
    cmp r12d, 1000000
    ja .Lusage
    inc rdi
    jmp .Lparse
.Lcheck_limit:
    cmp r12d, 2
    jb .Lusage

.Lallocate:
    # i번째 바이트는 2i+1의 합성수 여부를 나타낸다. 1은 검사에서 제외한다.
    lea edi, [r12 + 1]
    shr edi, 1
    mov esi, 1
    call calloc@PLT
    test rax, rax
    jz .Lfailure
    mov r13, rax
    mov rdi, rax
    mov esi, r12d
    call mark_composites

    lea rdi, [rip + title]
    mov esi, r12d
    xor eax, eax
    call printf@PLT
    # 유일한 짝수 소수인 2부터 출력한다. 나머지는 홀수만 순회한다.
    mov ebx, 2
    xor r14d, r14d
    xor r15d, r15d
.Lprint:
    lea rdi, [rip + cell]
    mov esi, ebx
    xor eax, eax
    call printf@PLT
    inc r14d
    inc r15d
    cmp r15d, 10
    jne .Ladvance
    mov edi, 10
    call putchar@PLT
    xor r15d, r15d
.Ladvance:
    # 2에서 3으로, 그 뒤에는 2씩 전진한다.
    inc ebx
    or ebx, 1
    cmp ebx, r12d
    ja .Lsummary
    mov eax, ebx
    shr eax, 1
    cmp byte ptr [r13 + rax], 0
    jne .Ladvance
    jmp .Lprint

.Lsummary:
    test r15d, r15d
    jz .Lcount
    mov edi, 10
    call putchar@PLT
.Lcount:
    lea rdi, [rip + total]
    mov esi, r14d
    xor eax, eax
    call printf@PLT
    mov rdi, r13
    call free@PLT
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
    jmp .Ldone
.Lfailure:
    lea rdi, [rip + memory_error]
    call perror@PLT
    mov eax, 1
.Ldone:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
.size main, .-main

# rdi에 체의 시작 주소, esi에 상한을 받는다.
# p보다 작은 인수를 갖는 배수는 이미 표시되었으므로 p의 제곱에서 시작한다.
.type mark_composites, @function
mark_composites:
    mov ecx, 3
.Lfactor:
    mov eax, ecx
    imul eax, ecx
    cmp eax, esi
    ja .Lmarked
    mov edx, ecx
    shr edx, 1
    cmp byte ptr [rdi + rdx], 0
    jne .Lnext_factor
.Lmark:
    mov edx, eax
    shr edx, 1
    mov byte ptr [rdi + rdx], 1
    lea eax, [rax + rcx*2]          # 다음 홀수 배수는 2p만큼 떨어져 있다.
    cmp eax, esi
    jbe .Lmark
.Lnext_factor:
    add ecx, 2
    jmp .Lfactor
.Lmarked:
    ret
.size mark_composites, .-mark_composites

.section .note.GNU-stack,"",@progbits
