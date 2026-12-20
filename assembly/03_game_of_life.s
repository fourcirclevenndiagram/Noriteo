# 콘웨이의 생명 게임에서 글라이더와 진동자, 고정형의 변화를 비교한다.
# gcc assembly/03_game_of_life.s -o demo
# ./demo
.intel_syntax noprefix
.equ WIDTH, 23
.equ HEIGHT, 13
.equ STRIDE, WIDTH + 2
.equ FRAME, STRIDE * (HEIGHT + 2)
.equ FIRST, STRIDE + 1
.equ LAST, 10

.section .rodata
title:
    .asciz "Conway's Game of Life  |  B3/S23  |  fixed dead boundary"
labels:
    .asciz "Generation 0               Generation 5               Generation 10"
border:
    .asciz "+-----------------------+  +-----------------------+  +-----------------------+"
pop_fmt:
    .asciz "Live cells: %-15uLive cells: %-15uLive cells: %u\n"
symbols:
    .ascii " O"
# 좌측 위가 (0, 0)인 (x, y) 좌표 쌍으로 초기 배치를 적는다.
seed:
    .byte 2,1, 3,2, 1,3, 2,3, 3,3             # 글라이더
    .byte 10,3, 11,3, 12,3                      # 블링커
    .byte 18,2, 19,2, 18,3, 19,3                # 블록
    .byte 11,9, 12,9, 13,9, 10,10, 11,10, 12,10 # 두꺼비
    .byte 17,8, 18,8, 17,9, 18,9                # 비콘의 위쪽
    .byte 19,10, 20,10, 19,11, 20,11            # 비콘의 아래쪽
.equ SEED_COUNT, (. - seed) / 2

.section .bss
frames:
    .skip FRAME * (LAST + 1)
.balign 4
population:
    .skip 4 * (LAST + 1)
row:
    .skip 3 * (WIDTH + 2) + 4 + 1

.text
.globl main
.type main, @function
main:
    push rbx
    push r12
    push r13
    lea r12, frames+FIRST[rip]
    lea r13, population[rip]
    lea rdi, seed[rip]
    xor ecx, ecx
.Lseed:
    movzx eax, byte ptr [rdi + rcx * 2 + 1]
    imul eax, eax, STRIDE
    movzx edx, byte ptr [rdi + rcx * 2]
    add eax, edx
    mov byte ptr [r12 + rax], 1
    inc ecx
    cmp ecx, SEED_COUNT
    jb .Lseed
    mov [r13], ecx
    mov ebx, 1
.Lsimulate:
    mov rdi, r12
    call evolve
    mov [r13 + rbx * 4], eax
    add r12, FRAME
    inc ebx
    cmp ebx, LAST
    jbe .Lsimulate
    lea rdi, title[rip]
    call puts@PLT
    lea rdi, labels[rip]
    call puts@PLT
    lea rdi, border[rip]
    call puts@PLT

    # 같은 행의 세 시점을 한 줄에 모아 80열 터미널에서 비교한다.
    lea r12, frames+FIRST[rip]
    mov ebx, HEIGHT
.Lrow:
    lea rdi, row[rip]
    mov rsi, r12
    call draw_board_row
    mov word ptr [rdi], 0x2020
    add rdi, 2
    lea rsi, [r12 + 5 * FRAME]
    call draw_board_row
    mov word ptr [rdi], 0x2020
    add rdi, 2
    lea rsi, [r12 + 10 * FRAME]
    call draw_board_row
    mov byte ptr [rdi], 0
    lea rdi, row[rip]
    call puts@PLT
    add r12, STRIDE
    dec ebx
    jnz .Lrow
    lea rdi, border[rip]
    call puts@PLT
    lea rdi, pop_fmt[rip]
    mov esi, [r13]
    mov edx, [r13 + 5 * 4]
    mov ecx, [r13 + 10 * 4]
    xor eax, eax
    call printf@PLT
    xor eax, eax
    pop r13
    pop r12
    pop rbx
    ret
.size main, . - main

# rdi는 이전 세대의 좌측 위 칸이다. 다음 프레임을 채우고 생존 수를 반환한다.
.type evolve, @function
evolve:
    xor eax, eax
    mov r8d, HEIGHT
.Lnext_row:
    mov ecx, WIDTH
.Lcell:
    # 사방에 죽은 칸이 한 줄씩 있으므로 가장자리도 똑같이 계산할 수 있다.
    mov dl, [rdi - STRIDE - 1]
    add dl, [rdi - STRIDE]
    add dl, [rdi - STRIDE + 1]
    add dl, [rdi - 1]
    add dl, [rdi + 1]
    add dl, [rdi + STRIDE - 1]
    add dl, [rdi + STRIDE]
    add dl, [rdi + STRIDE + 1]
    # 이웃 3개면 태어나거나 살아남고, 2개면 현재 상태를 유지한다.
    cmp dl, 3
    sete r9b
    cmp dl, 2
    sete dl
    and dl, [rdi]
    or dl, r9b
    mov [rdi + FRAME], dl
    movzx edx, dl
    add eax, edx
    inc rdi
    dec ecx
    jnz .Lcell
    add rdi, STRIDE - WIDTH
    dec r8d
    jnz .Lnext_row
    ret
.size evolve, . - evolve

# rsi의 보드에서 한 줄을 읽어 rdi에 쓴다. rdi는 다음 출력 위치를 가리킨다.
.type draw_board_row, @function
draw_board_row:
    lea rdx, symbols[rip]
    mov byte ptr [rdi], '|'
    inc rdi
    xor ecx, ecx
.Ldraw:
    movzx eax, byte ptr [rsi + rcx]
    mov al, [rdx + rax]
    mov [rdi + rcx], al
    inc ecx
    cmp ecx, WIDTH
    jb .Ldraw
    mov byte ptr [rdi + WIDTH], '|'
    add rdi, WIDTH + 1
    ret
.size draw_board_row, . - draw_board_row
.section .note.GNU-stack,"",@progbits
