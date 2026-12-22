# 다익스트라 알고리즘으로 출발점에서 각 지점까지의 시간과 결승 경로를 찾는다.
# 빌드와 실행  gcc assembly/05_shortest_path.s -o demo && ./demo
# 읽는 법: GNU as의 Intel 문법으로, 보통 "명령어 목적지, 원본" 순서다.
# x86-64 Linux의 System V ABI: 정수/포인터 인수는 rdi, rsi, rdx, rcx, r8, r9 순서다.
# 일반 정수 반환값은 rax(eax), 실수 반환값은 xmm0에 놓인다.
# rbx와 r12~r15는 호출받은 함수가 보존해야 하며, 호출 전에 rsp는 16바이트 정렬을 맞춘다.
# rip 상대 주소 지정은 현재 명령어 위치를 기준으로 데이터의 주소를 구해 위치 독립 코드를 만든다.
# .L로 시작하는 레이블은 어셈블러 내부 분기 표지다. cmp/test 이후 jcc가 플래그를 읽어 분기한다.
# call printf@PLT처럼 외부 함수는 PLT를 통해 호출하며, 가변 인수 호출 전 AL에는 사용한 XMM 레지스터 수를 둔다.
.intel_syntax noprefix
.equ NODES, 7
.equ START, 0
.equ GOAL, 6
.equ INF, 0x7fffffff

# 읽기 전용 데이터: 출력 형식, 테이블, 상수 등을 저장한다. .asciz는 끝에 NUL을 붙인다.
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

# 링커가 주소를 재배치한 뒤 읽기 전용으로 사용하는 포인터 테이블이다.
.section .data.rel.ro
.balign 8
names:      .quad gate, bridge, garden, clock, harbor, tower, finish

# 초기값이 0인 저장 공간. .skip으로 필요한 바이트 수만 예약한다.
.section .bss
.balign 4
times:      .skip 4 * NODES
previous:   .skip 4 * NODES
visited:    .skip NODES
path:       .skip NODES

# 이제 실제로 CPU가 실행할 명령어 영역이다.
.section .text
# main 심볼을 외부에 공개하여 C 런타임이 이 함수를 호출할 수 있게 한다.
.globl main
.type main, @function
# rbx=최단 시간, r12=직전 정점, r13=이름 테이블, r14=인접 행렬, r15=방문 여부 배열 주소다.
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
# 모든 시간은 INF(아직 모름), 직전 정점은 -1로 설정한다. 출발점만 거리 0이다.
.Linit:
    mov DWORD PTR [rbx + 4*rcx], INF
    mov DWORD PTR [r12 + 4*rcx], -1
    inc ecx
    cmp ecx, NODES
    jb .Linit
    mov DWORD PTR [rbx + 4*START], 0

# 아직 확정하지 않은 정점 가운데 거리가 가장 짧은 것을 고른다.
# 방문하지 않은 정점을 선형 탐색하여 최소 거리를 선택한다. 작은 그래프에서는 우선순위 큐 없이 구현할 수 있다.
.Lchoose:
    mov esi, INF
    xor ecx, ecx
# esi는 현재 발견한 최소 거리, edx는 그 정점 인덱스, ecx는 스캔 인덱스다.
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
    # 인접 행렬의 각 행은 NODES바이트다. 정점 번호*행 크기로 출발 행을 구한다.
    imul edi, edx, NODES
    add rdi, r14

# 현재 정점을 거치는 편이 더 빠르면 시간과 직전 정점을 함께 바꾼다.
    xor ecx, ecx
# 완화(relaxation): 현재까지 최단 거리 + 간선 비용이 기존 후보보다 작을 때만 교체한다.
.Lrelax:
    # movsx는 부호를 확장한다. 연결 없음(-1)을 양수 255로 읽지 않기 위해 필요하다.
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

# 각 정점에 대해 거리 또는 unreachable 메시지를 출력한다.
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
# previous 배열을 따라 목표에서 시작점까지 역순으로 경로를 모은다.
.Lbacktrack:
    mov BYTE PTR [r15 + r14], al
    inc r14d
    mov eax, DWORD PTR [r12 + 4*rax]
    cmp eax, -1
    jne .Lbacktrack
# 모은 경로를 역순으로 출력하여 출발점에서 목표로 가는 순서를 되살린다.
.Lstep:
    dec r14d
    movzx eax, BYTE PTR [r15 + r14]
    mov rsi, QWORD PTR [r13 + 8*rax]
    # dec가 설정한 ZF는 mov/movzx가 변경하지 않으므로 남은 인덱스 0 여부를 여기서 판단할 수 있다.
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
# 링커에 실행 가능한 스택이 필요하지 않음을 알려 주는 메타데이터다.
.section .note.GNU-stack,"",@progbits
