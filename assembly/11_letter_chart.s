# 표준 입력의 영문자를 대소문자 구별 없이 집계해 막대그래프로 그린다.
# gcc assembly/11_letter_chart.s -o demo
# printf 'Banana bread!' | ./demo
# 비율의 분모는 ASCII 영문자 수다. 가장 긴 막대는 40칸이다.

# 읽는 법: GNU as의 Intel 문법으로, 보통 "명령어 목적지, 원본" 순서다.
# x86-64 Linux의 System V ABI: 정수/포인터 인수는 rdi, rsi, rdx, rcx, r8, r9 순서다.
# 일반 정수 반환값은 rax(eax), 실수 반환값은 xmm0에 놓인다.
# rbx와 r12~r15는 호출받은 함수가 보존해야 하며, 호출 전에 rsp는 16바이트 정렬을 맞춘다.
# rip 상대 주소 지정은 현재 명령어 위치를 기준으로 데이터의 주소를 구해 위치 독립 코드를 만든다.
# .L로 시작하는 레이블은 어셈블러 내부 분기 표지다. cmp/test 이후 jcc가 플래그를 읽어 분기한다.
# call printf@PLT처럼 외부 함수는 PLT를 통해 호출하며, 가변 인수 호출 전 AL에는 사용한 XMM 레지스터 수를 둔다.
.intel_syntax noprefix
.equ LETTERS, 26
.equ BLOCK_SIZE, 4096
.equ BAR_WIDTH, 40

# 읽기 전용 데이터: 출력 형식, 테이블, 상수 등을 저장한다. .asciz는 끝에 NUL을 붙인다.
.section .rodata
title:
    .asciz "ASCII letters: %lu   Peak count: %lu\n"
row_fmt:
    .asciz "%c %10lu  %3lu.%02lu%%  %.*s\n"
bar:
    .fill BAR_WIDTH, 1, '#'
    .byte 0
empty:
    .asciz "No ASCII letters found."
read_error:
    .asciz "letter_chart: failed to read stdin\n"
write_error:
    .asciz "letter_chart: failed to write stdout\n"

# 초기값이 0인 저장 공간. .skip으로 필요한 바이트 수만 예약한다.
.section .bss
.balign 16
counts:
    .skip LETTERS * 8
buffer:
    .skip BLOCK_SIZE

# 이제 실제로 CPU가 실행할 명령어 영역이다.
.section .text
# main 심볼을 외부에 공개하여 C 런타임이 이 함수를 호출할 수 있게 한다.
.globl main
.type main, @function
# counts의 각 원소는 8바이트 정수다. rbx는 카운트 배열 주소를 보관한다.
main:
    push rbx
    push r12
    push r13
    push r14
    push r15
    lea rbx, [rip + counts]
    xor r12d, r12d                 # 전체 영문자 수
    xor r13d, r13d                 # 가장 많은 글자의 출현 수

# 입력을 한 글자씩 시스템 호출하는 대신 4096바이트씩 읽어 처리한다.
.Lread:
    lea rdi, [rip + buffer]
    mov esi, 1
    mov edx, BLOCK_SIZE
    mov rcx, [rip + stdin]
    call fread@PLT
    test rax, rax
    jz .Lend
    lea rdi, [rip + buffer]
    lea rsi, [rdi + rax]
# 0x20 비트를 OR하여 대소문자를 통합한 후 a를 빼고 0~25에 들어오는 경우만 집계한다.
.Lcount:
    movzx eax, byte ptr [rdi]
    inc rdi
    # ASCII 영문자의 대문자와 소문자는 5번 비트만 다르다.
    or eax, 32
    sub eax, 'a'
    # jae는 부호 없는 비교라 a보다 작은 값도 범위 밖으로 제외한다.
    cmp eax, LETTERS
    jae .Lnext
    inc r12
    mov rcx, [rbx + rax * 8]
    inc rcx
    mov [rbx + rax * 8], rcx
    cmp r13, rcx
    cmovb r13, rcx
.Lnext:
    cmp rdi, rsi
    jb .Lcount
    jmp .Lread

# 입력에 오류가 없고 문자가 하나라도 있을 때만 비율 계산에 진입한다(0으로 나누기 방지).
.Lend:
    mov rdi, [rip + stdin]
    call ferror@PLT
    test eax, eax
    jnz .Lread_failed
    test r12, r12
    jz .Lempty
    lea rdi, [rip + title]
    mov rsi, r12
    mov rdx, r13
    xor eax, eax
    call printf@PLT
    test eax, eax
    js .Lwrite_failed

    xor r14d, r14d
# 현재 문자의 빈도 r15를 사용해 최대 빈도 대비 막대 길이와 전체 대비 비율을 구한다.
.Lrow:
    mov r15, [rbx + r14 * 8]
    # 128비트 곱을 사용해 큰 빈도에서도 중간 계산의 넘침을 막는다.
    # 길이는 올림하여 한 번만 등장한 문자도 막대가 보이게 한다.
    mov eax, BAR_WIDTH
    # 64비트 곱의 결과는 rdx:rax 128비트에 놓이고 이어지는 div는 이 전체 값을 나눈다.
    mul r15
    div r13
    xor r9d, r9d
    test rdx, rdx
    # 나머지가 0이 아니면 길이의 몫에 1을 더해 올림한다.
    setne r9b
    add r9d, eax

    # 전체 출현 수의 절반을 더해 백분율을 소수점 두 자리로 반올림한다.
    mov eax, 10000
    mul r15
    mov rcx, r12
    shr rcx, 1
    add rax, rcx
    # 낮은 64비트에 더할 때 넘친 캐리를 상위 64비트에 더하여 128비트 합을 유지한다.
    adc rdx, 0
    div r12
    xor edx, edx
    mov ecx, 100
    div rcx
    # 백분율을 100으로 나눈 몫은 정수부, 나머지는 소수 두 자리다. 부동소수점 없이 표시한다.
    mov rcx, rax
    mov r8, rdx

    # 일곱 번째 인수인 막대 문자열은 스택에 전달한다.
    sub rsp, 16
    lea rax, [rip + bar]
    # printf 인수 중 정수 레지스터 6개를 초과한 7번째 인수는 스택으로 전달한다.
    mov [rsp], rax
    lea rdi, [rip + row_fmt]
    lea esi, [r14 + 'A']
    mov rdx, r15
    xor eax, eax
    call printf@PLT
    add rsp, 16
    test eax, eax
    js .Lwrite_failed
    inc r14d
    cmp r14d, LETTERS
    jb .Lrow
    jmp .Lflush

.Lempty:
    lea rdi, [rip + empty]
    call puts@PLT
    test eax, eax
    js .Lwrite_failed
.Lflush:
    mov rdi, [rip + stdout]
    call fflush@PLT
    test eax, eax
    jz .Lreturn
.Lwrite_failed:
    lea rdi, [rip + write_error]
    jmp .Lreport
.Lread_failed:
    lea rdi, [rip + read_error]
.Lreport:
    mov rsi, [rip + stderr]
    call fputs@PLT
    mov eax, 2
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
