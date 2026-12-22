# 네 팀의 12구간 마블 레이스. 매 구간의 노면과 이전 속도가 다음 기록에 영향을 준다.
# 빌드   gcc assembly/17_marble_race.s -o demo
# 실행   ./demo 42         시드 1..2147483646, 생략하면 42
# 출력   각 열은 누적 시간(ms)이며 +는 부스터, -는 자갈, .은 일반 노면이다.
# 읽는 법: GNU as의 Intel 문법으로, 보통 "명령어 목적지, 원본" 순서다.
# x86-64 Linux의 System V ABI: 정수/포인터 인수는 rdi, rsi, rdx, rcx, r8, r9 순서다.
# 일반 정수 반환값은 rax(eax), 실수 반환값은 xmm0에 놓인다.
# rbx와 r12~r15는 호출받은 함수가 보존해야 하며, 호출 전에 rsp는 16바이트 정렬을 맞춘다.
# rip 상대 주소 지정은 현재 명령어 위치를 기준으로 데이터의 주소를 구해 위치 독립 코드를 만든다.
# .L로 시작하는 레이블은 어셈블러 내부 분기 표지다. cmp/test 이후 jcc가 플래그를 읽어 분기한다.
# call printf@PLT처럼 외부 함수는 PLT를 통해 호출하며, 가변 인수 호출 전 AL에는 사용한 XMM 레지스터 수를 둔다.
.intel_syntax noprefix
.equ SECTORS, 12
.equ TEAMS, 4
.equ MODULUS, 2147483647

# 읽기 전용 데이터: 출력 형식, 테이블, 상수 등을 저장한다. .asciz는 끝에 NUL을 붙인다.
.section .rodata
usage:      .asciz "Usage: %s [seed from 1 to 2147483646]\n"
title:      .asciz "MARBLE SPRINT    seed %u    |    + boost   - gravel   . road\n"
header:     .asciz "Sector      Coral     Azure      Lime      Gold    (ms)"
row_label:  .asciz "  %02d  "
cell:       .asciz "  %7u%c"
finish:     .asciz "\nFinal standings"
result:     .asciz "  %u. %-5s   %5u ms   (+%u ms)\n"
names:      .asciz "Coral"
            .asciz "Azure"
            .ascii "Lime\0\0"
            .ascii "Gold\0\0"

# 초기값이 0인 저장 공간. .skip으로 필요한 바이트 수만 예약한다.
.section .bss
.balign 16
elapsed:    .zero TEAMS * 4
drift:      .zero TEAMS * 4
seed:       .zero 4
previous:   .zero 4

# 이제 실제로 CPU가 실행할 명령어 영역이다.
.text
# main 심볼을 외부에 공개하여 C 런타임이 이 함수를 호출할 수 있게 한다.
.globl main
.type main, @function
# rbx는 팀 인덱스 또는 프로그램명, r12d=구간/등수 반복 변수, r14/r15는 누적 시간과 이전 구간 시간차 배열이다.
main:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, [rsi]
    mov eax, 42
    cmp edi, 1
    je .Lstart
    cmp edi, 2
    jne .Lusage
    mov rsi, [rsi + 8]
    xor eax, eax
# 시드는 1~MODULUS-1로 제한하며 모든 시드를 정수 입력으로 검증한다.
.Ldigit:
    movzx edx, byte ptr [rsi]
    test edx, edx
    jz .Lparsed
    sub edx, '0'
    cmp edx, 9
    ja .Lusage
    imul rax, rax, 10
    add rax, rdx
    cmp rax, MODULUS
    jae .Lusage
    inc rsi
    jmp .Ldigit
.Lparsed:
    test eax, eax
    jz .Lusage
.Lstart:
    mov [rip + seed], eax
    mov esi, eax
    lea rdi, [rip + title]
    xor eax, eax
    call printf@PLT
    lea rdi, [rip + header]
    call puts@PLT
    lea r14, [rip + elapsed]
    lea r15, [rip + drift]
    mov r12d, 1
# 구간마다 네 팀의 기록을 열 단위로 계산한다.
.Lsector:
    lea rdi, [rip + row_label]
    mov esi, r12d
    xor eax, eax
    call printf@PLT
    xor ebx, ebx
# Park-Miller 수열의 다음 상태 = (이전 상태*48271) mod MODULUS. 64비트 곱으로 중간 결과를 보존한다.
.Lrace:
    # 같은 시드로 같은 경기를 재현하는 Park-Miller 수열.
    mov eax, [rip + seed]
    imul rax, rax, 48271
    xor edx, edx
    mov ecx, MODULUS
    # rdx:rax를 모듈러 상수로 나눈 나머지를 새 시드로 저장한다.
    div rcx
    mov [rip + seed], edx

    # 726가지 경우를 121단계의 미세한 시간차와 6가지 노면 추첨으로 나눈다.
    mov eax, edx
    xor edx, edx
    mov ecx, 726
    div ecx
    mov eax, edx
    xor edx, edx
    mov ecx, 6
    div ecx
    # 몫은 0~120이므로 -60~60ms의 잡음으로 바꾼다. sar는 이전 시간차의 부호를 유지한 채 절반을 계산한다.
    sub eax, 60
    mov ecx, [r15 + rbx*4]
    sar ecx, 1
    add eax, ecx
    test edx, edx
    jz .Lboost
    cmp edx, 5
    je .Lgravel
    mov edx, '.'
    jmp .Lrecord
# 노면 추첨의 0은 시간차 -150ms의 부스터를 뜻한다.
.Lboost:
    sub eax, 150
    mov edx, '+'
    jmp .Lrecord
# 노면 추첨의 5는 시간차 +150ms의 자갈길을 뜻하며 1~4는 일반 노면이다.
.Lgravel:
    add eax, 150
    mov edx, '-'
# 이번 시간차를 다음 구간의 drift에 보존하고 기본 시간 1000ms를 더해 누적 기록을 만든다.
.Lrecord:
    mov [r15 + rbx*4], eax
    add eax, 1000
    add [r14 + rbx*4], eax
    mov esi, [r14 + rbx*4]
    lea rdi, [rip + cell]
    xor eax, eax
    call printf@PLT
    inc ebx
    cmp ebx, TEAMS
    jb .Lrace
    mov edi, 10
    call putchar@PLT
    inc r12d
    cmp r12d, SECTORS
    jbe .Lsector

    # 매번 가장 작은 미출력 시간을 찾는다. 동률이면 공동 등수로 표시한다.
    lea rdi, [rip + finish]
    call puts@PLT
    xor r12d, r12d
    xor r13d, r13d
    xor r15d, r15d
# 미출력 팀 중 최솟값을 반복 탐색하는 선택 정렬 방식의 순위 출력이다.
.Lrank:
    mov ecx, -1
    xor eax, eax
.Lscan:
    cmp [r14 + rax*4], ecx
    jae .Lnext
    mov ebx, eax
    mov ecx, [r14 + rax*4]
.Lnext:
    inc eax
    cmp eax, TEAMS
    jb .Lscan
    # 값을 부호 없는 최댓값으로 표시해 이미 출력한 팀이 다시 뽑히지 않게 한다.
    mov dword ptr [r14 + rbx*4], -1
    inc r12d
    cmp r12d, 1
    # 첫 출력 기록을 우승 기록으로 저장해 뒤 팀들의 차이를 계산할 기준으로 삼는다.
    cmove r13d, ecx
    # 직전 시간과 같으면 직전 등수(r15d)를 유지한다.
    cmp ecx, [rip + previous]
    cmovne r15d, r12d
    mov [rip + previous], ecx
    mov esi, r15d
    imul edx, ebx, 6
    lea rax, [rip + names]
    add rdx, rax
    mov r8d, ecx
    sub r8d, r13d
    lea rdi, [rip + result]
    xor eax, eax
    call printf@PLT
    cmp r12d, TEAMS
    jb .Lrank
    xor eax, eax
    jmp .Ldone
.Lusage:
    mov rdx, rbx
    lea rsi, [rip + usage]
    mov edi, 2
    xor eax, eax
    call dprintf@PLT
    mov eax, 2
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
