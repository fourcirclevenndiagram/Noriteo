# 다익스트라 알고리즘으로 출발점에서 각 지점까지의 시간과 결승 경로를 찾는다.
# 빌드와 실행  gcc assembly/05_shortest_path.s -o demo && ./demo
.intel_syntax noprefix
.equ NODES, 7
.equ START, 0
.equ GOAL, 6
.equ INF, 0x7fffffff

.section .rodata
# 이동 시간은 분 단위이며, -1은 직접 연결된 길이 없다는 뜻이다.
roads:
    .byte  0,  7,  3, 12, -1, -1, -1
    .byte  7,  0,  2,  3,  8, -1, -1
    .byte  3,  2,  0, -1,  7, -1, -1
    .byte 12,  3, -1,  0,  1,  6, -1
    .byte -1,  8,  7,  1,  0,  2,  7
    .byte -1, -1, -1,  6,  2,  0,  3
    .byte -1, -1, -1, -1,  7,  3,  0
gate:       .asciz "Start"
bridge:     .asciz "Bridge"
garden:     .asciz "Garden"
clock:      .asciz "Clock"
harbor:     .asciz "Harbor"
tower:      .asciz "Tower"
finish:     .asciz "Finish"
header:     .asciz "SHORTEST TIMES  /  minutes from Start"
time_fmt:   .asciz "  %-10s %2d min\n"
none_fmt:   .asciz "  %-10s unreachable\n"
best_fmt:   .asciz "\nFastest route (%d min)\n"
step_fmt:   .asciz "%s -> "
no_route:   .asciz "No route to the finish."

.section .data.rel.ro
.balign 8
names:      .quad gate, bridge, garden, clock, harbor, tower, finish

.section .bss
.balign 4
times:      .skip 4 * NODES
previous:   .skip 4 * NODES
visited:    .skip NODES
path:       .skip NODES

.section .text
.globl main
.type main, @function
main:
    push rbx
    push r12
    push r13
    push r14
    push r15
    lea rbx, [rip + times]
    lea r12, [rip + previous]
    lea r13, [rip + names]
    lea r14, [rip + roads]
    lea r15, [rip + visited]
    xor ecx, ecx
.Linit:
    mov DWORD PTR [rbx + 4*rcx], INF
    mov DWORD PTR [r12 + 4*rcx], -1
    inc ecx
    cmp ecx, NODES
    jb .Linit
    mov DWORD PTR [rbx + 4*START], 0

# 아직 확정하지 않은 정점 가운데 거리가 가장 짧은 것을 고른다.
.Lchoose:
    mov esi, INF
    xor ecx, ecx
.Lscan:
    cmp BYTE PTR [r15 + rcx], 0
    jne .Lnext
    cmp DWORD PTR [rbx + 4*rcx], esi
    jae .Lnext
    mov esi, DWORD PTR [rbx + 4*rcx]
    mov edx, ecx
.Lnext:
    inc ecx
    cmp ecx, NODES
    jb .Lscan
    cmp esi, INF
    je .Lreport
    mov BYTE PTR [r15 + rdx], 1
    imul edi, edx, NODES
    add rdi, r14

# 현재 정점을 거치는 편이 더 빠르면 시간과 직전 정점을 함께 바꾼다.
    xor ecx, ecx
.Lrelax:
    movsx eax, BYTE PTR [rdi + rcx]
    test eax, eax
    js .Lskip
    add eax, esi
    cmp eax, DWORD PTR [rbx + 4*rcx]
    jae .Lskip
    mov DWORD PTR [rbx + 4*rcx], eax
    mov DWORD PTR [r12 + 4*rcx], edx
.Lskip:
    inc ecx
    cmp ecx, NODES
    jb .Lrelax
    jmp .Lchoose

.Lreport:
    lea rdi, [rip + header]
    call puts@PLT
    xor r14d, r14d
.Lrow:
    mov rsi, QWORD PTR [r13 + 8*r14]
    mov edx, DWORD PTR [rbx + 4*r14]
    lea rdi, [rip + time_fmt]
    cmp edx, INF
    jne .Lprint
    lea rdi, [rip + none_fmt]
.Lprint:
    xor eax, eax
    call printf@PLT
    inc r14d
    cmp r14d, NODES
    jb .Lrow
    mov esi, DWORD PTR [rbx + 4*GOAL]
    cmp esi, INF
    je .Lunreachable
    lea rdi, [rip + best_fmt]
    xor eax, eax
    call printf@PLT

# 결승점에서 거꾸로 따라가며 모은 경로를 마지막 원소부터 출력한다.
    lea r15, [rip + path]
    xor r14d, r14d
    mov eax, GOAL
.Lbacktrack:
    mov BYTE PTR [r15 + r14], al
    inc r14d
    mov eax, DWORD PTR [r12 + 4*rax]
    cmp eax, -1
    jne .Lbacktrack
.Lstep:
    dec r14d
    movzx eax, BYTE PTR [r15 + r14]
    mov rsi, QWORD PTR [r13 + 8*rax]
    jz .Ldestination
    lea rdi, [rip + step_fmt]
    xor eax, eax
    call printf@PLT
    jmp .Lstep
.Ldestination:
    mov rdi, rsi
    call puts@PLT
    xor eax, eax
    jmp .Lreturn
.Lunreachable:
    lea rdi, [rip + no_route]
    call puts@PLT
    mov eax, 1
.Lreturn:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
.size main, .-main
.section .note.GNU-stack,"",@progbits
