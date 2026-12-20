# 0/1 배낭 문제로 무게 제한 안에서 점수가 가장 높은 과일 상자 조합을 고른다.
# 빌드와 실행  gcc assembly/06_knapsack.s -o demo && ./demo
.intel_syntax noprefix
.equ LIMIT, 16
.equ ROW_BYTES, (LIMIT + 1) * 4

.section .rodata
# 같은 인덱스의 무게, 점수, 이름이 상자 하나를 나타낸다.
weights:    .long 4, 2, 6, 3, 5, 7, 1, 8
.equ ITEMS, (. - weights) / 4
points:     .long 19, 12, 25, 14, 28, 33, 4, 39
apple:      .asciz "Apple"
berry:      .asciz "Strawberry"
orange:     .asciz "Orange"
pear:       .asciz "Pear"
grape:      .asciz "Grape"
melon:      .asciz "Melon"
cherry:     .asciz "Cherry"
mango:      .asciz "Mango"
title:      .asciz "FRUIT DELIVERY  /  %d kg capacity, one box of each kind\n\n"
heading:    .asciz "Load   Box           Weight    Score"
row_fmt:    .asciz " [%c]   %-12s   %2d kg     %3d\n"
summary:    .asciz "\nLoaded %d boxes, %d of %d kg. Best score = %d\n"

.section .data.rel.ro
.balign 8
names:      .quad apple, berry, orange, pear, grape, melon, cherry, mango

.section .bss
.balign 4
# dp[i][w]는 앞의 i개 상자와 무게 한도 w에서 얻을 수 있는 최대 점수다.
# 상자가 없을 때의 점수는 모든 열에서 0이다.
dp:         .skip (ITEMS + 1) * ROW_BYTES
packed:     .skip ITEMS

.section .text
.globl main
.type main, @function
main:
    push rbx
    push r12
    push r13
    push r14
    push r15
    lea rbx, [rip + dp]
    lea r12, [rip + weights]
    lea r13, [rip + points]
    xor r14d, r14d

# rbx는 이전 행, rdi는 새 행이다. 두 후보를 모두 이전 행에서 읽어
# 한 상자를 여러 번 선택하는 경우를 배제한다.
.Lbox:
    mov r8d, DWORD PTR [r12 + 4*r14]
    mov r9d, DWORD PTR [r13 + 4*r14]
    lea rdi, [rbx + ROW_BYTES]
    xor ecx, ecx
.Lcapacity:
    mov eax, DWORD PTR [rbx + 4*rcx]
    cmp ecx, r8d
    jb .Lstore
    mov edx, ecx
    sub edx, r8d
    mov edx, DWORD PTR [rbx + 4*rdx]
    add edx, r9d
    cmp edx, eax
    cmova eax, edx
.Lstore:
    mov DWORD PTR [rdi + 4*rcx], eax
    inc ecx
    cmp ecx, LIMIT
    jbe .Lcapacity
    mov rbx, rdi
    inc r14d
    cmp r14d, ITEMS
    jb .Lbox

# 점수가 그대로면 현재 상자를 싣지 않는다. 동점일 때도 이 규칙을 따른다.
    lea r15, [rip + packed]
    mov ecx, LIMIT
.Ltrace:
    dec r14d
    mov eax, DWORD PTR [rbx + 4*rcx]
    sub rbx, ROW_BYTES
    cmp eax, DWORD PTR [rbx + 4*rcx]
    je .Lleave
    mov BYTE PTR [r15 + r14], 1
    sub ecx, DWORD PTR [r12 + 4*r14]
.Lleave:
    test r14d, r14d
    jnz .Ltrace

    lea rdi, [rip + title]
    mov esi, LIMIT
    xor eax, eax
    call printf@PLT
    lea rdi, [rip + heading]
    call puts@PLT
    lea rbx, [rip + names]
.Llist:
    mov esi, ' '
    cmp BYTE PTR [r15 + r14], 0
    je .Lshow
    mov esi, 'x'
.Lshow:
    mov rdx, QWORD PTR [rbx + 8*r14]
    mov ecx, DWORD PTR [r12 + 4*r14]
    mov r8d, DWORD PTR [r13 + 4*r14]
    lea rdi, [rip + row_fmt]
    xor eax, eax
    call printf@PLT
    inc r14d
    cmp r14d, ITEMS
    jb .Llist

# 복원한 명세로 무게와 점수를 다시 더해 최적값과 일치하는지 확인한다.
    xor esi, esi
    xor edx, edx
    xor r8d, r8d
.Lcheck:
    dec r14d
    cmp BYTE PTR [r15 + r14], 0
    je .Lskip
    inc esi
    add edx, DWORD PTR [r12 + 4*r14]
    add r8d, DWORD PTR [r13 + 4*r14]
.Lskip:
    test r14d, r14d
    jnz .Lcheck
    mov eax, 1
    cmp edx, LIMIT
    ja .Ldone
    cmp r8d, DWORD PTR [rip + dp + ITEMS * ROW_BYTES + LIMIT * 4]
    jne .Ldone
    mov ecx, LIMIT
    lea rdi, [rip + summary]
    xor eax, eax
    call printf@PLT
    xor eax, eax
.Ldone:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
.size main, .-main
.section .note.GNU-stack,"",@progbits
