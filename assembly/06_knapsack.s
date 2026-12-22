# 0/1 배낭 문제로 무게 제한 안에서 점수가 가장 높은 과일 상자 조합을 고른다.
# 빌드와 실행  gcc assembly/06_knapsack.s -o demo && ./demo
# 읽는 법: GNU as의 Intel 문법으로, 보통 "명령어 목적지, 원본" 순서다.
# x86-64 Linux의 System V ABI: 정수/포인터 인수는 rdi, rsi, rdx, rcx, r8, r9 순서다.
# 일반 정수 반환값은 rax(eax), 실수 반환값은 xmm0에 놓인다.
# rbx와 r12~r15는 호출받은 함수가 보존해야 하며, 호출 전에 rsp는 16바이트 정렬을 맞춘다.
# rip 상대 주소 지정은 현재 명령어 위치를 기준으로 데이터의 주소를 구해 위치 독립 코드를 만든다.
# .L로 시작하는 레이블은 어셈블러 내부 분기 표지다. cmp/test 이후 jcc가 플래그를 읽어 분기한다.
# call printf@PLT처럼 외부 함수는 PLT를 통해 호출하며, 가변 인수 호출 전 AL에는 사용한 XMM 레지스터 수를 둔다.
.intel_syntax noprefix
.equ LIMIT, 16
.equ ROW_BYTES, (LIMIT + 1) * 4

# 읽기 전용 데이터: 출력 형식, 테이블, 상수 등을 저장한다. .asciz는 끝에 NUL을 붙인다.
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

# 링커가 주소를 재배치한 뒤 읽기 전용으로 사용하는 포인터 테이블이다.
.section .data.rel.ro
.balign 8
names:      .quad apple, berry, orange, pear, grape, melon, cherry, mango

# 초기값이 0인 저장 공간. .skip으로 필요한 바이트 수만 예약한다.
.section .bss
.balign 4
# dp[i][w]는 앞의 i개 상자와 무게 한도 w에서 얻을 수 있는 최대 점수다.
# 상자가 없을 때의 점수는 모든 열에서 0이다.
dp:         .skip (ITEMS + 1) * ROW_BYTES
packed:     .skip ITEMS

# 이제 실제로 CPU가 실행할 명령어 영역이다.
.section .text
# main 심볼을 외부에 공개하여 C 런타임이 이 함수를 호출할 수 있게 한다.
.globl main
.type main, @function
# rbx는 DP 행 주소, r12/r13은 무게/점수 배열, r14d는 현재 상자 번호다.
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
# 현재 상자의 무게 r8d, 점수 r9d를 읽고 이전 DP 행 바로 뒤에 새 행을 계산한다.
.Lbox:
    mov r8d, DWORD PTR [r12 + 4*r14]
    mov r9d, DWORD PTR [r13 + 4*r14]
    lea rdi, [rbx + ROW_BYTES]
    xor ecx, ecx
# 각 0~LIMIT 용량에 대해 안 싣기=dp[i-1][w], 싣기=dp[i-1][w-weight]+score 중 최댓값을 찾는다.
.Lcapacity:
    mov eax, DWORD PTR [rbx + 4*rcx]
    # 현재 용량보다 무거운 상자는 싣는 후보를 만들 수 없다.
    cmp ecx, r8d
    jb .Lstore
    mov edx, ecx
    sub edx, r8d
    mov edx, DWORD PTR [rbx + 4*rdx]
    add edx, r9d
    cmp edx, eax
    # 조건부 이동: edx 점수가 eax보다 클 때만 eax를 교체한다.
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
# 마지막 행의 최대 용량부터 시작해 DP 행을 거꾸로 읽으며 선택된 상자를 재구성한다.
.Ltrace:
    dec r14d
    mov eax, DWORD PTR [rbx + 4*rcx]
    sub rbx, ROW_BYTES
    cmp eax, DWORD PTR [rbx + 4*rcx]
    je .Lleave
    mov BYTE PTR [r15 + r14], 1
    # 현재 상자를 선택했으면 그 무게를 남은 용량에서 빼고 이전 행으로 돌아간다.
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
# packed 배열의 0/1을 확인하여 선택한 상자는 x 표시하고 나머지는 공백으로 출력한다.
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
# 복원한 목록으로 총 수량-총 무게-총 점수를 독립적으로 검산한다.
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
    # 복원 점수와 DP 테이블 마지막 칸을 비교하여 다르면 종료 코드 1을 반환한다.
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
# 링커에 실행 가능한 스택이 필요하지 않음을 알려 주는 메타데이터다.
.section .note.GNU-stack,"",@progbits
