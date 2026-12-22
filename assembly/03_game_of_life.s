# 콘웨이의 생명 게임에서 글라이더와 진동자, 고정형의 변화를 비교한다.
# gcc assembly/03_game_of_life.s -o demo
# ./demo
# 읽는 법: GNU as의 Intel 문법으로, 보통 "명령어 목적지, 원본" 순서다.
# x86-64 Linux의 System V ABI: 정수/포인터 인수는 rdi, rsi, rdx, rcx, r8, r9 순서다.
# 일반 정수 반환값은 rax(eax), 실수 반환값은 xmm0에 놓인다.
# rbx와 r12~r15는 호출받은 함수가 보존해야 하며, 호출 전에 rsp는 16바이트 정렬을 맞춘다.
# rip 상대 주소 지정은 현재 명령어 위치를 기준으로 데이터의 주소를 구해 위치 독립 코드를 만든다.
# .L로 시작하는 레이블은 어셈블러 내부 분기 표지다. cmp/test 이후 jcc가 플래그를 읽어 분기한다.
# call printf@PLT처럼 외부 함수는 PLT를 통해 호출하며, 가변 인수 호출 전 AL에는 사용한 XMM 레지스터 수를 둔다.
.intel_syntax noprefix
.equ WIDTH, 23
.equ HEIGHT, 13
.equ STRIDE, WIDTH + 2
.equ FRAME, STRIDE * (HEIGHT + 2)
.equ FIRST, STRIDE + 1
.equ LAST, 10

# 읽기 전용 데이터: 출력 형식, 테이블, 상수 등을 저장한다. .asciz는 끝에 NUL을 붙인다.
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

# 초기값이 0인 저장 공간. .skip으로 필요한 바이트 수만 예약한다.
.section .bss
frames:
    .skip FRAME * (LAST + 1)
.balign 4
population:
    .skip 4 * (LAST + 1)
row:
    .skip 3 * (WIDTH + 2) + 4 + 1

# 이제 실제로 CPU가 실행할 명령어 영역이다.
.text
# main 심볼을 외부에 공개하여 C 런타임이 이 함수를 호출할 수 있게 한다.
.globl main
.type main, @function
# r12는 현재 프레임 안 첫 셀 주소, r13은 세대별 생존 수 배열, ebx는 세대/행 반복 변수다.
main:
    push rbx
    push r12
    push r13
    lea r12, frames+FIRST[rip]
    lea r13, population[rip]
    lea rdi, seed[rip]
    xor ecx, ecx
# 초기 좌표쌍의 y에 STRIDE를 곱하고 x를 더하면 1차원 배열의 인덱스가 된다.
.Lseed:
    # 두 바이트씩 배치된 (x,y) 쌍에서 y를 읽는다. movzx는 상위 비트를 0으로 확장한다.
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
# 세대를 하나 생성한 뒤 프레임 크기만큼 주소를 이동한다. 이전 세대를 보존하여 나중에 비교할 수 있다.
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
# 시점 0, 5, 10의 동일한 행을 출력 버퍼에 이어 그린다.
.Lrow:
    lea rdi, row[rip]
    mov rsi, r12
    call draw_board_row
    # 리틀엔디언에서 0x2020은 공백 두 바이트다. 문자열 사이 간격을 넣는다.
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
# eax는 다음 프레임의 생존 수, r8d는 남은 행, ecx는 남은 열에 사용한다.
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
    # sete는 비교 결과가 같으면 1을 쓴다. (이웃=3) OR ((이웃=2) AND 기존 셀) 식으로 분기 없이 갱신한다.
    cmp dl, 3
    sete r9b
    cmp dl, 2
    sete dl
    and dl, [rdi]
    or dl, r9b
    # 이전 칸에서 FRAME만큼 떨어진 별도 프레임에 기록해야 동시에 갱신되는 규칙을 유지한다.
    mov [rdi + FRAME], dl
    movzx edx, dl
    add eax, edx
    inc rdi
    dec ecx
    jnz .Lcell
    # 한 행이 끝났으므로 경계 칸을 건너 다음 행의 첫 실제 칸으로 이동한다.
    add rdi, STRIDE - WIDTH
    dec r8d
    jnz .Lnext_row
    ret
.size evolve, . - evolve

# rsi의 보드에서 한 줄을 읽어 rdi에 쓴다. rdi는 다음 출력 위치를 가리킨다.
.type draw_board_row, @function
# 문자열을 쓰는 포인터 rdi를 직접 전진시킨다. main에서 프레임 3개의 출력을 편리하게 이어 붙인다.
draw_board_row:
    lea rdx, symbols[rip]
    mov byte ptr [rdi], '|'
    inc rdi
    xor ecx, ecx
# 배열의 생존 상태(0/1)를 문자(symbols)로 바꾼다. 양끝에 테두리 |를 배치한다.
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
# 링커에 실행 가능한 스택이 필요하지 않음을 알려 주는 메타데이터다.
.section .note.GNU-stack,"",@progbits
