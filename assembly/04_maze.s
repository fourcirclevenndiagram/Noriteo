# 깊이 우선 탐색으로 미로를 만들고 출발점에서 도착점까지의 길을 표시한다.
# gcc assembly/04_maze.s -o demo
# ./demo
# 읽는 법: GNU as의 Intel 문법으로, 보통 "명령어 목적지, 원본" 순서다.
# x86-64 Linux의 System V ABI: 정수/포인터 인수는 rdi, rsi, rdx, rcx, r8, r9 순서다.
# 일반 정수 반환값은 rax(eax), 실수 반환값은 xmm0에 놓인다.
# rbx와 r12~r15는 호출받은 함수가 보존해야 하며, 호출 전에 rsp는 16바이트 정렬을 맞춘다.
# rip 상대 주소 지정은 현재 명령어 위치를 기준으로 데이터의 주소를 구해 위치 독립 코드를 만든다.
# .L로 시작하는 레이블은 어셈블러 내부 분기 표지다. cmp/test 이후 jcc가 플래그를 읽어 분기한다.
# call printf@PLT처럼 외부 함수는 PLT를 통해 호출하며, 가변 인수 호출 전 AL에는 사용한 XMM 레지스터 수를 둔다.
.intel_syntax noprefix
.equ COLS, 31
.equ ROWS, 13
.equ WIDTH, COLS * 2 + 1
.equ HEIGHT, ROWS * 2 + 1
.equ PITCH, WIDTH + 2
.equ FIRST, PITCH * 2 + 2
.equ GOAL, PITCH * ROWS * 2 + COLS * 2
.equ SEED, 314159

# 읽기 전용 데이터: 출력 형식, 테이블, 상수 등을 저장한다. .asciz는 끝에 NUL을 붙인다.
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

# 초기값이 0인 저장 공간. .skip으로 필요한 바이트 수만 예약한다.
.section .bss
# 테두리 밖을 한 줄 더 감싸므로 두 칸 떨어진 이웃도 배열 안에 있다.
grid:
    .skip (HEIGHT + 2) * PITCH
.balign 4
path:
    .skip COLS * ROWS * 4
choices:
    .skip 4 * 4

# 이제 실제로 CPU가 실행할 명령어 영역이다.
.text
# main 심볼을 외부에 공개하여 C 런타임이 이 함수를 호출할 수 있게 한다.
.globl main
.type main, @function
# rbx는 미로 배열, r12는 DFS 경로 배열, r13d는 현재 깊이, r14d는 난수 상태, r15d는 정답 길이다.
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
    # ecx번 만큼 al의 바이트를 rdi가 가리키는 위치에 연속으로 기록한다.
    rep stosb
    lea rdi, [rbx + FIRST]
    mov ecx, ROWS
.Lrow:
    xor edx, edx
# 방은 벽 사이에 두 칸 간격으로 놓는다. ?는 아직 방문하지 않았다는 표시다.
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
# 경로 배열의 마지막 원소부터 상하좌우로 미방문 이웃을 찾는다.
.Lvisit:
    mov r8d, [r12 + 4 * r13]
    xor r9d, r9d
    xor ecx, ecx
# moves의 상대 인덱스를 현재 위치에 더하여 후보 방의 배열 위치를 구한다.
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
    # 후보 수가 0이면 막다른 곳이므로 경로 스택에서 한 칸 되돌아간다.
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
    # edx:eax를 후보 개수로 나누면 나머지 edx가 0부터 후보 수-1까지의 선택 인덱스다.
    div r9d
    mov eax, [r11 + 4 * rdx]

    # 두 방의 배열 인덱스 평균은 그 사이의 벽이다.
    lea edx, [rax + r8]
    shr edx, 1
    # 통로의 벽과 목적지의 ?를 공백으로 바꾸면 해당 방은 다시 미방문 후보에 포함되지 않는다.
    mov byte ptr [rbx + rdx], ' '
    mov byte ptr [rbx + rax], ' '
    inc r13d
    mov [r12 + 4 * r13], eax
    # 목표에 도착했을 때의 DFS 스택을 정답으로 남긴다. 생성 자체는 모든 방을 방문할 때까지 계속된다.
    cmp eax, GOAL
    jne .Lvisit

    # 새 방으로만 길을 뚫으므로 경로는 유일하다. 이후 나머지 방도 방문한다.
    lea r15d, [r13 + r13]
    mov ecx, r13d
# 방 사이 연결도 한 칸이므로 깊이*2가 문자 격자에서의 실제 걸음 수다. 경로에 점을 새긴다.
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

# 정답 경로를 포함한 완성 미로를 화면에 출력한다.
.Ldisplay:
    lea rdi, title[rip]
    call puts@PLT
    lea r12, [rbx + PITCH + 1]
    mov r13d, HEIGHT
# %.*s 포맷은 폭 WIDTH 안에서만 출력한다. 미로 행은 NUL로 끝나지 않아도 안전하다.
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
# 링커에 실행 가능한 스택이 필요하지 않음을 알려 주는 메타데이터다.
.section .note.GNU-stack,"",@progbits
