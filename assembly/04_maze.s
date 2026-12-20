# 깊이 우선 탐색으로 미로를 만들고 출발점에서 도착점까지의 길을 표시한다.
# gcc assembly/04_maze.s -o demo
# ./demo
.intel_syntax noprefix
.equ COLS, 31
.equ ROWS, 13
.equ WIDTH, COLS * 2 + 1
.equ HEIGHT, ROWS * 2 + 1
.equ PITCH, WIDTH + 2
.equ FIRST, PITCH * 2 + 2
.equ GOAL, PITCH * ROWS * 2 + COLS * 2
.equ SEED, 314159

.section .rodata
title:
    .asciz "Depth-first maze  |  S start  |  E exit  |  . route"
row_fmt:
    .asciz "%.*s\n"
summary:
    .asciz "%u rooms, %u passages. Route length: %u steps.\n"
.balign 4
moves:
    .long -2, 2, -2 * PITCH, 2 * PITCH

.section .bss
# 테두리 밖을 한 줄 더 감싸므로 두 칸 떨어진 이웃도 배열 안에 있다.
grid:
    .skip (HEIGHT + 2) * PITCH
.balign 4
path:
    .skip COLS * ROWS * 4
choices:
    .skip 4 * 4

.text
.globl main
.type main, @function
main:
    push rbx
    push r12
    push r13
    push r14
    push r15
    lea rbx, grid[rip]
    lea r12, path[rip]
    xor r13d, r13d
    mov r14d, SEED
    xor r15d, r15d

    # 홀수 행과 홀수 열이 만나는 곳에 미방문 방을 배치한다.
    mov rdi, rbx
    mov ecx, (HEIGHT + 2) * PITCH
    mov al, '#'
    rep stosb
    lea rdi, [rbx + FIRST]
    mov ecx, ROWS
.Lrow:
    xor edx, edx
.Lroom:
    mov byte ptr [rdi + 2 * rdx], '?'
    inc edx
    cmp edx, COLS
    jb .Lroom
    add rdi, 2 * PITCH
    dec ecx
    jnz .Lrow

    # path[0..r13]은 출발점에서 현재 방까지 이어진 경로다.
    mov dword ptr [r12], FIRST
    mov byte ptr [rbx + FIRST], 'S'
    lea r10, moves[rip]
    lea r11, choices[rip]
.Lvisit:
    mov r8d, [r12 + 4 * r13]
    xor r9d, r9d
    xor ecx, ecx
.Lneighbors:
    mov eax, [r10 + 4 * rcx]
    add eax, r8d
    cmp byte ptr [rbx + rax], '?'
    jne .Lskip
    mov [r11 + 4 * r9], eax
    inc r9d
.Lskip:
    inc ecx
    cmp ecx, 4
    jb .Lneighbors
    test r9d, r9d
    jnz .Lpick
    # 갈 곳이 없으면 직전 방으로 돌아가 남은 이웃을 다시 찾는다.
    dec r13d
    jns .Lvisit
    jmp .Ldisplay

.Lpick:
    # xorshift32로 같은 시드에서 같은 미로가 나오게 한다.
    mov eax, r14d
    shl eax, 13
    xor r14d, eax
    mov eax, r14d
    shr eax, 17
    xor r14d, eax
    mov eax, r14d
    shl eax, 5
    xor r14d, eax
    mov eax, r14d
    xor edx, edx
    div r9d
    mov eax, [r11 + 4 * rdx]

    # 두 방의 배열 인덱스 평균은 그 사이의 벽이다.
    lea edx, [rax + r8]
    shr edx, 1
    mov byte ptr [rbx + rdx], ' '
    mov byte ptr [rbx + rax], ' '
    inc r13d
    mov [r12 + 4 * r13], eax
    cmp eax, GOAL
    jne .Lvisit

    # 새 방으로만 길을 뚫으므로 경로는 유일하다. 이후 나머지 방도 방문한다.
    lea r15d, [r13 + r13]
    mov ecx, r13d
.Ltrace:
    mov eax, [r12 + 4 * rcx]
    mov byte ptr [rbx + rax], '.'
    add eax, [r12 + 4 * rcx - 4]
    shr eax, 1
    mov byte ptr [rbx + rax], '.'
    dec ecx
    jnz .Ltrace
    mov byte ptr [rbx + GOAL], 'E'
    jmp .Lvisit

.Ldisplay:
    lea rdi, title[rip]
    call puts@PLT
    lea r12, [rbx + PITCH + 1]
    mov r13d, HEIGHT
.Lprint:
    lea rdi, row_fmt[rip]
    mov esi, WIDTH
    mov rdx, r12
    xor eax, eax
    call printf@PLT
    add r12, PITCH
    dec r13d
    jnz .Lprint
    lea rdi, summary[rip]
    mov esi, COLS * ROWS
    mov edx, COLS * ROWS - 1
    mov ecx, r15d
    xor eax, eax
    call printf@PLT
    xor eax, eax
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
.size main, . - main
.section .note.GNU-stack,"",@progbits
