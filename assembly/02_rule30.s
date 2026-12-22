# 한 칸에서 출발해 자라는 1차원 셀룰러 오토마톤을 그린다.
# gcc assembly/02_rule30.s -o demo
# ./demo 또는 ./demo 90  (규칙 번호 0~255)
# 읽는 법: GNU as의 Intel 문법으로, 보통 "명령어 목적지, 원본" 순서다.
# x86-64 Linux의 System V ABI: 정수/포인터 인수는 rdi, rsi, rdx, rcx, r8, r9 순서다.
# 일반 정수 반환값은 rax(eax), 실수 반환값은 xmm0에 놓인다.
# rbx와 r12~r15는 호출받은 함수가 보존해야 하며, 호출 전에 rsp는 16바이트 정렬을 맞춘다.
# rip 상대 주소 지정은 현재 명령어 위치를 기준으로 데이터의 주소를 구해 위치 독립 코드를 만든다.
# .L로 시작하는 레이블은 어셈블러 내부 분기 표지다. cmp/test 이후 jcc가 플래그를 읽어 분기한다.
# call printf@PLT처럼 외부 함수는 PLT를 통해 호출하며, 가변 인수 호출 전 AL에는 사용한 XMM 레지스터 수를 둔다.
.intel_syntax noprefix
.equ WIDTH, 73
.equ ROWS, 37

# 읽기 전용 데이터: 출력 형식, 테이블, 상수 등을 저장한다. .asciz는 끝에 NUL을 붙인다.
.section .rodata
heading:
    .asciz "Rule %u  |  %u cells  |  outside cells are always off\n"
line_fmt:
    .asciz "%2u |%s|\n"
total_fmt:
    .asciz "Active cells across %u generations: %u / %u\n"
usage:
    .asciz "Usage: %s [rule from 0 to 255]\n"
symbols:
    .ascii " #"

# 초기값이 0인 저장 공간. .skip으로 필요한 바이트 수만 예약한다.
.section .bss
# 양쪽 끝의 여분 한 칸은 항상 0이다. 출력 문자열은 따로 채운다.
board_a:
    .skip WIDTH + 2
board_b:
    .skip WIDTH + 2
line:
    .skip WIDTH + 1

# 이제 실제로 CPU가 실행할 명령어 영역이다.
.text
# main 심볼을 외부에 공개하여 C 런타임이 이 함수를 호출할 수 있게 한다.
.globl main
.type main, @function
# rbx는 처음에는 프로그램명 주소, 뒤에는 누적 활성 셀 수다. r14d는 규칙 번호, r15d는 세대 번호를 가진다.
main:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, [rsi]
    # 기본 규칙을 30으로 두고 명령행 인수가 하나만 추가되면 parse_rule로 검사한다.
    mov r14d, 30
    cmp edi, 1
    je .Lstart
    cmp edi, 2
    jne .Lusage
    mov rdi, [rsi + 8]
    call parse_rule
    # 최상위 부호 비트를 js로 검사하므로 -1 오류와 정상적인 0~255를 구분한다.
    test eax, eax
    js .Lusage
    mov r14d, eax
# 두 보드 중 현재 세대는 r12, 다음 세대는 r13이 가리킨다. 가운데 한 칸만 켠다.
.Lstart:
    lea rdi, heading[rip]
    mov esi, r14d
    mov edx, WIDTH
    xor eax, eax
    call printf@PLT
    # 첫 실제 칸 앞에 0으로 채워진 경계 칸을 하나 남긴 주소다.
    lea r12, board_a+1[rip]
    lea r13, board_b+1[rip]
    mov byte ptr [r12 + WIDTH / 2], 1
    xor r15d, r15d
    xor ebx, ebx
# 교대로 보드를 갱신하면서 ROWS개의 세대를 출력한다.
.Lgeneration:
    lea rdi, line[rip]
    lea rsi, symbols[rip]
    xor ecx, ecx
# 셀 값을 0 또는 1로 읽어 누적하고 symbols 테이블에서 공백 또는 #을 고른다.
.Lrender:
    movzx eax, byte ptr [r12 + rcx]
    add ebx, eax
    mov al, [rsi + rax]
    mov [rdi + rcx], al
    inc ecx
    cmp ecx, WIDTH
    jb .Lrender
    mov rdx, rdi
    mov esi, r15d
    lea rdi, line_fmt[rip]
    xor eax, eax
    call printf@PLT
    inc r15d
    cmp r15d, ROWS
    je .Lsummary

    # 왼쪽, 가운데, 오른쪽 세 비트를 합쳐 0~7 사이의 번호를 만든다.
    xor ecx, ecx
.Lstep:
    movzx eax, byte ptr [r12 + rcx - 1]
    movzx edx, byte ptr [r12 + rcx]
    # lea는 메모리를 읽지 않고 주소 계산식만 계산하므로 2*x + y 같은 산술에도 쓴다.
    lea eax, [rdx + rax * 2]
    movzx edx, byte ptr [r12 + rcx + 1]
    lea eax, [rdx + rax * 2]
    # 규칙 번호에서 해당 비트를 읽는다. 30의 경우 00011110이다.
    # bit test는 규칙의 eax번째 비트를 CF로 복사한다. setc는 CF를 0/1 바이트로 변환한다.
    bt r14d, eax
    setc byte ptr [r13 + rcx]
    inc ecx
    cmp ecx, WIDTH
    jb .Lstep
    # 배열 전체를 복사하지 않고 두 버퍼의 주소를 교환하여 다음 세대로 넘어간다.
    xchg r12, r13
    jmp .Lgeneration
# 모든 활성 칸 수를 출력한 뒤 정상 종료 코드 0을 준비한다.
.Lsummary:
    lea rdi, total_fmt[rip]
    mov esi, ROWS
    mov edx, ebx
    mov ecx, WIDTH * ROWS
    xor eax, eax
    call printf@PLT
    xor eax, eax
    jmp .Ldone
.Lusage:
    mov rdx, rbx
    lea rsi, usage[rip]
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
.size main, . - main

# rdi의 십진 문자열을 읽고 잘못된 입력이면 -1을 반환한다.
# 정수 변환 도중에도 매 자리에서 상한을 검사한다.
.type parse_rule, @function
# 0~255 범위의 값을 10진 문자열에서 읽는 직접 구현이다.
parse_rule:
    xor eax, eax
    cmp byte ptr [rdi], 0
    je .Linvalid
# ASCII 숫자에서 0을 빼 0~9로 만들고 누적값에 10을 곱한 다음 새 자릿값을 더한다.
.Ldigit:
    movzx edx, byte ptr [rdi]
    sub edx, '0'
    cmp edx, 9
    ja .Linvalid
    imul eax, eax, 10
    add eax, edx
    cmp eax, 255
    ja .Linvalid
    inc rdi
    cmp byte ptr [rdi], 0
    jne .Ldigit
    ret
.Linvalid:
    mov eax, -1
    ret
.size parse_rule, . - parse_rule
# 링커에 실행 가능한 스택이 필요하지 않음을 알려 주는 메타데이터다.
.section .note.GNU-stack,"",@progbits
