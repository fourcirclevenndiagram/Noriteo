# 네 팀의 12구간 마블 레이스. 매 구간의 노면과 이전 속도가 다음 기록에 영향을 준다.
# 빌드   gcc assembly/17_marble_race.s -o demo
# 실행   ./demo 42         시드 1..2147483646, 생략하면 42
# 출력   각 열은 누적 시간(ms)이며 +는 부스터, -는 자갈, .은 일반 노면이다.
.intel_syntax noprefix
.equ SECTORS, 12
.equ TEAMS, 4
.equ MODULUS, 2147483647

.section .rodata
usage:      .asciz "Usage: %s [seed from 1 to 2147483646]\n"
title:      .asciz "MARBLE SPRINT    seed %u    |    + boost   - gravel   . road\n"
header:     .asciz "Sector      Coral     Azure      Lime      Gold    (ms)"
row_label:  .asciz "  %02d  "
cell:       .asciz "  %7u%c"
finish:     .asciz "\nFinal standings"
result:     .asciz "  %u. %-5s   %5u ms   (+%u ms)\n"
names:      .asciz "Coral"
            .asciz "Azure"
            .ascii "Lime\0\0"
            .ascii "Gold\0\0"

.section .bss
.balign 16
elapsed:    .zero TEAMS * 4
drift:      .zero TEAMS * 4
seed:       .zero 4
previous:   .zero 4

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
    mov eax, 42
    cmp edi, 1
    je .Lstart
    cmp edi, 2
    jne .Lusage
    mov rsi, [rsi + 8]
    xor eax, eax
.Ldigit:
    movzx edx, byte ptr [rsi]
    test edx, edx
    jz .Lparsed
    sub edx, '0'
    cmp edx, 9
    ja .Lusage
    imul rax, rax, 10
    add rax, rdx
    cmp rax, MODULUS
    jae .Lusage
    inc rsi
    jmp .Ldigit
.Lparsed:
    test eax, eax
    jz .Lusage
.Lstart:
    mov [rip + seed], eax
    mov esi, eax
    lea rdi, [rip + title]
    xor eax, eax
    call printf@PLT
    lea rdi, [rip + header]
    call puts@PLT
    lea r14, [rip + elapsed]
    lea r15, [rip + drift]
    mov r12d, 1
.Lsector:
    lea rdi, [rip + row_label]
    mov esi, r12d
    xor eax, eax
    call printf@PLT
    xor ebx, ebx
.Lrace:
    # 같은 시드로 같은 경기를 재현하는 Park-Miller 수열.
    mov eax, [rip + seed]
    imul rax, rax, 48271
    xor edx, edx
    mov ecx, MODULUS
    div rcx
    mov [rip + seed], edx

    # 726가지 경우를 121단계의 미세한 시간차와 6가지 노면 추첨으로 나눈다.
    mov eax, edx
    xor edx, edx
    mov ecx, 726
    div ecx
    mov eax, edx
    xor edx, edx
    mov ecx, 6
    div ecx
    sub eax, 60
    mov ecx, [r15 + rbx*4]
    sar ecx, 1
    add eax, ecx
    test edx, edx
    jz .Lboost
    cmp edx, 5
    je .Lgravel
    mov edx, '.'
    jmp .Lrecord
.Lboost:
    sub eax, 150
    mov edx, '+'
    jmp .Lrecord
.Lgravel:
    add eax, 150
    mov edx, '-'
.Lrecord:
    mov [r15 + rbx*4], eax
    add eax, 1000
    add [r14 + rbx*4], eax
    mov esi, [r14 + rbx*4]
    lea rdi, [rip + cell]
    xor eax, eax
    call printf@PLT
    inc ebx
    cmp ebx, TEAMS
    jb .Lrace
    mov edi, 10
    call putchar@PLT
    inc r12d
    cmp r12d, SECTORS
    jbe .Lsector

    # 매번 가장 작은 미출력 시간을 찾는다. 동률이면 공동 등수로 표시한다.
    lea rdi, [rip + finish]
    call puts@PLT
    xor r12d, r12d
    xor r13d, r13d
    xor r15d, r15d
.Lrank:
    mov ecx, -1
    xor eax, eax
.Lscan:
    cmp [r14 + rax*4], ecx
    jae .Lnext
    mov ebx, eax
    mov ecx, [r14 + rax*4]
.Lnext:
    inc eax
    cmp eax, TEAMS
    jb .Lscan
    mov dword ptr [r14 + rbx*4], -1
    inc r12d
    cmp r12d, 1
    cmove r13d, ecx
    # 직전 시간과 같으면 직전 등수(r15d)를 유지한다.
    cmp ecx, [rip + previous]
    cmovne r15d, r12d
    mov [rip + previous], ecx
    mov esi, r15d
    imul edx, ebx, 6
    lea rax, [rip + names]
    add rdx, rax
    mov r8d, ecx
    sub r8d, r13d
    lea rdi, [rip + result]
    xor eax, eax
    call printf@PLT
    cmp r12d, TEAMS
    jb .Lrank
    xor eax, eax
    jmp .Ldone
.Lusage:
    mov rdx, rbx
    lea rsi, [rip + usage]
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
.size main, .-main
.section .note.GNU-stack,"",@progbits
