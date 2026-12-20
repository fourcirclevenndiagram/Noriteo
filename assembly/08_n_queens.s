# 열과 대각선을 비트로 표시해 N개의 퀸 배치를 모두 세고 첫 번째 해를 그린다.
# 빌드와 실행  gcc assembly/08_n_queens.s -o demo && ./demo
# 크기 지정  ./demo 10  (기본 8, 허용 범위 1~14)
.intel_syntax noprefix
.equ MAX_N, 14

.section .rodata
usage:      .asciz "Usage: %s [board size 1..14]\n"
summary:    .asciz "%d-QUEENS  /  solutions = %lu\n"
intro:      .asciz "First solution (Q = queen)"
empty:      .asciz "No placement is possible."

.section .bss
.balign 8
total:      .skip 8
full_mask:  .skip 4
first:      .skip MAX_N
line:       .skip 2 * MAX_N

.section .text
# edi는 행 번호, esi는 점유한 열, edx와 ecx는 두 방향의 대각선 공격 범위다.
# 재귀 호출이 끝날 때 다음 후보를 고를 수 있도록 각 행의 상태를 보존한다.
.type search, @function
search:
    cmp esi, DWORD PTR [rip + full_mask]
    je .Lsolution
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov r12d, edi
    mov r13d, esi
    mov r14d, edx
    mov r15d, ecx
    mov ebx, esi
    or ebx, edx
    or ebx, ecx
    not ebx
    and ebx, DWORD PTR [rip + full_mask]
.Lcandidate:
    test ebx, ebx
    jz .Lbacktrack
    mov eax, ebx
    neg eax
    and eax, ebx
    xor ebx, eax

# 첫 해가 완성될 때까지는 선택한 열을 행별로 덮어쓴다.
    cmp QWORD PTR [rip + total], 0
    jne .Ldescend
    bsf r9d, eax
    lea r8, [rip + first]
    mov BYTE PTR [r8 + r12], r9b
.Ldescend:
    lea edi, [r12 + 1]
    mov esi, r13d
    or esi, eax
    mov edx, r14d
    or edx, eax
    shl edx, 1
    mov ecx, r15d
    or ecx, eax
    shr ecx, 1
    call search
    jmp .Lcandidate
.Lbacktrack:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
.Lsolution:
    inc QWORD PTR [rip + total]
    ret
.size search, .-search

.globl main
.type main, @function
main:
    push rbx
    push r12
    push r13
    mov r12d, 8
    cmp edi, 1
    je .Lsolve
    cmp edi, 2
    jne .Lusage
    mov rdx, QWORD PTR [rsi + 8]
    xor r12d, r12d
.Lparse:
    movzx eax, BYTE PTR [rdx]
    test eax, eax
    jz .Lvalidate
    sub eax, '0'
    cmp eax, 9
    ja .Lusage
    imul r12d, r12d, 10
    add r12d, eax
    cmp r12d, MAX_N
    ja .Lusage
    inc rdx
    jmp .Lparse
.Lvalidate:
    test r12d, r12d
    jz .Lusage

.Lsolve:
    mov ecx, r12d
    mov eax, 1
    shl eax, cl
    dec eax
    mov DWORD PTR [rip + full_mask], eax
    xor edi, edi
    xor esi, esi
    xor edx, edx
    xor ecx, ecx
    call search
    lea rdi, [rip + summary]
    mov esi, r12d
    mov rdx, QWORD PTR [rip + total]
    xor eax, eax
    call printf@PLT
    cmp QWORD PTR [rip + total], 0
    je .Lempty
    lea rdi, [rip + intro]
    call puts@PLT
    lea r13, [rip + first]
    xor ebx, ebx

# 한 행을 ". . . " 형태로 채운 다음 퀸을 표시하고 마지막 공백을 지운다.
.Lrow:
    lea rdi, [rip + line]
    mov ecx, r12d
    mov eax, 0x202e
    rep stosw
    mov BYTE PTR [rdi - 1], 0
    lea rdi, [rip + line]
    movzx eax, BYTE PTR [r13 + rbx]
    mov BYTE PTR [rdi + 2*rax], 'Q'
    call puts@PLT
    inc ebx
    cmp ebx, r12d
    jb .Lrow
    jmp .Lok
.Lempty:
    lea rdi, [rip + empty]
    call puts@PLT
.Lok:
    xor eax, eax
    jmp .Ldone
.Lusage:
    mov rdx, QWORD PTR [rsi]
    lea rsi, [rip + usage]
    mov rdi, QWORD PTR [rip + stderr@GOTPCREL]
    mov rdi, QWORD PTR [rdi]
    xor eax, eax
    call fprintf@PLT
    mov eax, 2
.Ldone:
    pop r13
    pop r12
    pop rbx
    ret
.size main, .-main
.section .note.GNU-stack,"",@progbits
