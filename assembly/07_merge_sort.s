# 부호 있는 32비트 정수를 안정 병합 정렬하고, 원래 순서의 역전 쌍을 센다.
# 빌드와 실행  gcc assembly/07_merge_sort.s -o demo && ./demo
.intel_syntax noprefix

.section .rodata
# 홀수 길이와 중복값을 넣어 마지막 구간과 동점 처리를 볼 수 있다.
input:      .long 14, -5, 0, 8, -11, 8, 25, -2, 3, 14, -9, 1, -5
.equ COUNT, (. - input) / 4
title:      .asciz "MERGE SORT  /  signed 32-bit integers"
before:     .asciz "Input      "
level:      .asciz "Width %2d   "
number:     .asciz " %3d"
stats:      .asciz "Sorted %d integers. Inversions in the input = %lu\n"

.section .bss
.balign 4
buffer_a:   .skip COUNT * 4
buffer_b:   .skip COUNT * 4

.section .text
# rdi에 들어온 배열을 한 줄로 출력한다.
.type print_row, @function
print_row:
    push r12
    push r13
    sub rsp, 8
    mov r12, rdi
    xor r13d, r13d
.Lprint_next:
    lea rdi, [rip + number]
    mov esi, DWORD PTR [r12 + 4*r13]
    xor eax, eax
    call printf@PLT
    inc r13d
    cmp r13d, COUNT
    jb .Lprint_next
    mov edi, 10
    call putchar@PLT
    add rsp, 8
    pop r13
    pop r12
    ret
.size print_row, .-print_row

.globl main
.type main, @function
main:
    push r12
    push r13
    push r14
    push r15
    sub rsp, 8
    lea r12, [rip + buffer_a]
    lea r13, [rip + buffer_b]
    lea rsi, [rip + input]
    mov rdi, r12
    mov ecx, COUNT
    rep movsd
    lea rdi, [rip + title]
    call puts@PLT
    lea rdi, [rip + before]
    xor eax, eax
    call printf@PLT
    mov rdi, r12
    call print_row

# r14는 병합할 각 구간의 폭이다. 한 단계가 끝나면 두 버퍼의 역할을 바꾼다.
    mov r14d, 1
    xor r15d, r15d
.Lpass:
    cmp r14d, COUNT
    jae .Lreport
    mov esi, COUNT
    xor r10d, r10d

# 두 읽기 구간은 [edx, r8d), [ecx, r9d)이며 r10d는 쓰기 위치다.
# 마지막 구간이 짧거나 오른쪽 구간이 없는 경우에도 끝을 넘지 않는다.
.Lpair:
    mov edx, r10d
    lea r8d, [r10 + r14]
    cmp r8d, esi
    cmova r8d, esi
    mov ecx, r8d
    lea r9d, [r8 + r14]
    cmp r9d, esi
    cmova r9d, esi
.Lpick:
    cmp edx, r8d
    jae .Lright
    cmp ecx, r9d
    jae .Lleft
    mov eax, DWORD PTR [r12 + 4*rdx]
    cmp eax, DWORD PTR [r12 + 4*rcx]
    jle .Lleft

# 오른쪽 값이 더 작으면 남은 왼쪽 값 모두와 역전 쌍을 이룬다.
    mov eax, r8d
    sub eax, edx
    add r15, rax
.Lright:
    mov eax, DWORD PTR [r12 + 4*rcx]
    inc ecx
    jmp .Lwrite
.Lleft:
    mov eax, DWORD PTR [r12 + 4*rdx]
    inc edx
.Lwrite:
    mov DWORD PTR [r13 + 4*r10], eax
    inc r10d
    cmp r10d, r9d
    jb .Lpick
    cmp r10d, esi
    jb .Lpair

    xchg r12, r13
    add r14d, r14d
    lea rdi, [rip + level]
    mov esi, r14d
    xor eax, eax
    call printf@PLT
    mov rdi, r12
    call print_row
    jmp .Lpass

.Lreport:
    lea rdi, [rip + stats]
    mov esi, COUNT
    mov rdx, r15
    xor eax, eax
    call printf@PLT
    xor eax, eax
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    ret
.size main, .-main
.section .note.GNU-stack,"",@progbits
