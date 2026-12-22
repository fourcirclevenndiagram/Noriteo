# 부호 있는 32비트 정수를 안정 병합 정렬하고, 원래 순서의 역전 쌍을 센다.
# 빌드와 실행  gcc assembly/07_merge_sort.s -o demo && ./demo
# 읽는 법: GNU as의 Intel 문법으로, 보통 "명령어 목적지, 원본" 순서다.
# x86-64 Linux의 System V ABI: 정수/포인터 인수는 rdi, rsi, rdx, rcx, r8, r9 순서다.
# 일반 정수 반환값은 rax(eax), 실수 반환값은 xmm0에 놓인다.
# rbx와 r12~r15는 호출받은 함수가 보존해야 하며, 호출 전에 rsp는 16바이트 정렬을 맞춘다.
# rip 상대 주소 지정은 현재 명령어 위치를 기준으로 데이터의 주소를 구해 위치 독립 코드를 만든다.
# .L로 시작하는 레이블은 어셈블러 내부 분기 표지다. cmp/test 이후 jcc가 플래그를 읽어 분기한다.
# call printf@PLT처럼 외부 함수는 PLT를 통해 호출하며, 가변 인수 호출 전 AL에는 사용한 XMM 레지스터 수를 둔다.
.intel_syntax noprefix

# 읽기 전용 데이터: 출력 형식, 테이블, 상수 등을 저장한다. .asciz는 끝에 NUL을 붙인다.
.section .rodata
# 홀수 길이와 중복값을 넣어 마지막 구간과 동점 처리를 볼 수 있다.
input:      .long 14, -5, 0, 8, -11, 8, 25, -2, 3, 14, -9, 1, -5
.equ COUNT, (. - input) / 4
title:      .asciz "MERGE SORT  /  signed 32-bit integers"
before:     .asciz "Input      "
level:      .asciz "Width %2d   "
number:     .asciz " %3d"
stats:      .asciz "Sorted %d integers. Inversions in the input = %lu\n"

# 초기값이 0인 저장 공간. .skip으로 필요한 바이트 수만 예약한다.
.section .bss
.balign 4
buffer_a:   .skip COUNT * 4
buffer_b:   .skip COUNT * 4

# 이제 실제로 CPU가 실행할 명령어 영역이다.
.section .text
# rdi에 들어온 배열을 한 줄로 출력한다.
.type print_row, @function
# 호출 후에도 배열 주소와 인덱스를 유지하기 위해 r12/r13을 사용한다. 스택을 16바이트 경계로 맞춘다.
print_row:
    push r12
    push r13
    sub rsp, 8
    mov r12, rdi
    xor r13d, r13d
# 인덱스에 원소 폭 4바이트를 곱하여 부호 있는 정수를 하나씩 읽고 출력한다.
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

# main 심볼을 외부에 공개하여 C 런타임이 이 함수를 호출할 수 있게 한다.
.globl main
.type main, @function
# r12/r13은 교대 사용되는 두 배열, r14는 병합 구간 폭, r15는 전체 역전 수다.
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
    # ecx번의 4바이트 복사로 입력 배열을 쓰기 가능한 buffer_a로 복제한다.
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
# 폭 1,2,4,8...의 순서로 인접한 정렬 구간을 병합하는 bottom-up 반복이다.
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
# 두 구간 중 먼저 소진된 쪽이 있는지 검사한 후 두 첫 원소를 비교한다.
.Lpick:
    cmp edx, r8d
    jae .Lright
    cmp ecx, r9d
    jae .Lleft
    mov eax, DWORD PTR [r12 + 4*rdx]
    cmp eax, DWORD PTR [r12 + 4*rcx]
    # jle는 부호 있는 비교 결과에 따른다. 같은 값이면 왼쪽을 먼저 선택해 안정성을 유지한다.
    jle .Lleft

# 오른쪽 값이 더 작으면 남은 왼쪽 값 모두와 역전 쌍을 이룬다.
    mov eax, r8d
    sub eax, edx
    add r15, rax
# 오른쪽 원소를 선택하고 해당 읽기 포인터를 전진시킨다.
.Lright:
    mov eax, DWORD PTR [r12 + 4*rcx]
    inc ecx
    jmp .Lwrite
.Lleft:
    mov eax, DWORD PTR [r12 + 4*rdx]
    inc edx
# 선택한 원소를 별도 출력 배열에 쓰고 다음 위치를 처리한다.
.Lwrite:
    mov DWORD PTR [r13 + 4*r10], eax
    inc r10d
    cmp r10d, r9d
    jb .Lpick
    cmp r10d, esi
    jb .Lpair

    # 이번에 정렬된 출력 배열을 다음 반복의 입력 배열로 바꾼다. 복사 비용을 아낀다.
    xchg r12, r13
    add r14d, r14d
    lea rdi, [rip + level]
    mov esi, r14d
    xor eax, eax
    call printf@PLT
    mov rdi, r12
    call print_row
    jmp .Lpass

# 폭이 전체 원소 수 이상이 되면 정렬이 끝난다. 64비트 역전 수를 출력한다.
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
# 링커에 실행 가능한 스택이 필요하지 않음을 알려 주는 메타데이터다.
.section .note.GNU-stack,"",@progbits
