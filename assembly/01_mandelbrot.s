# 만델브로 집합을 문자로 그린다. julia 인수를 주면 줄리아 집합을 그린다.
# gcc assembly/01_mandelbrot.s -o demo
# ./demo 또는 ./demo julia
# 읽는 법: GNU as의 Intel 문법으로, 보통 "명령어 목적지, 원본" 순서다.
# x86-64 Linux의 System V ABI: 정수/포인터 인수는 rdi, rsi, rdx, rcx, r8, r9 순서다.
# 일반 정수 반환값은 rax(eax), 실수 반환값은 xmm0에 놓인다.
# rbx와 r12~r15는 호출받은 함수가 보존해야 하며, 호출 전에 rsp는 16바이트 정렬을 맞춘다.
# rip 상대 주소 지정은 현재 명령어 위치를 기준으로 데이터의 주소를 구해 위치 독립 코드를 만든다.
# .L로 시작하는 레이블은 어셈블러 내부 분기 표지다. cmp/test 이후 jcc가 플래그를 읽어 분기한다.
# call printf@PLT처럼 외부 함수는 PLT를 통해 호출하며, 가변 인수 호출 전 AL에는 사용한 XMM 레지스터 수를 둔다.
.intel_syntax noprefix
.equ WIDTH, 79
.equ HEIGHT, 33
.equ LIMIT, 96

# 읽기 전용 데이터: 출력 형식, 테이블, 상수 등을 저장한다. .asciz는 끝에 NUL을 붙인다.
.section .rodata
mandel_title:
    .asciz "Mandelbrot set"
julia_title:
    .asciz "Julia set  |  c = -0.8 + 0.156i"
option:
    .asciz "julia"
usage:
    .asciz "Usage: %s [julia]\n"
summary:
    .asciz "%u of %u pixels stayed bounded for %u iterations.\n"
shades:
    .ascii "   .,:;irsXA253hMHGS#9B&"
.equ DARKEST, . - shades - 1
.balign 8
step_x:
    .double 0.046875
step_y:
    .double 0.078125
julia_x:
    .double -0.8
julia_y:
    .double 0.156
radius_squared:
    .double 4.0

# 초기값이 0인 저장 공간. .skip으로 필요한 바이트 수만 예약한다.
.section .bss
scanline:
    .skip WIDTH + 1

# 이제 실제로 CPU가 실행할 명령어 영역이다.
.text
# main 심볼을 외부에 공개하여 C 런타임이 이 함수를 호출할 수 있게 한다.
.globl main
.type main, @function
# argc는 edi, argv는 rsi로 받는다. r14d는 줄리아 모드, r12d/r13d는 행/열, r15d는 한도 이내 점의 수다.
main:
    push rbx
    push r12
    push r13
    push r14
    push r15
    # argv 포인터를 함수 호출 이후에도 보존하도록 rbx에 저장한다.
    mov rbx, rsi
    xor r14d, r14d
    lea rax, mandel_title[rip]
    cmp edi, 1
    je .Lrender
    cmp edi, 2
    jne .Lusage
    # 64비트 포인터는 8바이트이므로 argv[1]의 주소는 argv+8이다.
    mov rdi, [rbx + 8]
    lea rsi, option[rip]
    call strcmp@PLT
    # strcmp의 반환값 0이면 두 문자열이 같다. test는 값을 바꾸지 않고 플래그만 설정한다.
    test eax, eax
    jne .Lusage
    mov r14d, 1
    lea rax, julia_title[rip]
# 선택한 집합 이름을 출력하고 행 버퍼 주소, 행 인덱스 및 집계를 초기화한다.
.Lrender:
    mov rdi, rax
    call puts@PLT
    lea rbx, scanline[rip]
    xor r15d, r15d
    xor r12d, r12d
.Lrow:
    xor r13d, r13d
# 정수 격자 좌표를 복소평면 좌표로 바꾸는 내부 루프다.
.Lpixel:
    # 만델브로 집합은 원점을 오른쪽에 두고 줄리아 집합은 중앙에 둔다.
    mov eax, r13d
    sub eax, WIDTH / 2
    test r14d, r14d
    jnz .Lscale
    sub eax, 10
# cvtsi2sd는 정수를 배정밀도 실수로 변환한다. mulsd는 스칼라 실수 곱셈이다.
.Lscale:
    cvtsi2sd xmm0, eax
    mulsd xmm0, step_x[rip]
    mov eax, r12d
    sub eax, HEIGHT / 2
    cvtsi2sd xmm1, eax
    mulsd xmm1, step_y[rip]
    mov edi, r14d
    # xmm0/xmm1 = 좌표, edi = 모드로 호출하여 반복 횟수를 eax로 돌려받는다.
    call escape_time
    cmp eax, LIMIT + 1
    je .Lbounded
    # 빠르게 벗어난 점은 밝게, 늦게 벗어난 점은 짙게 표시한다.
    mov edx, DARKEST
    cmp eax, edx
    # 조건부 이동으로 그림 문자 테이블의 마지막 인덱스보다 커지지 않게 제한한다.
    cmova eax, edx
    lea rdx, shades[rip]
    mov al, [rdx + rax]
    jmp .Lplot
.Lbounded:
    inc r15d
    mov al, '@'
# al 한 바이트를 행에 쓰고 모든 열을 채우면 puts로 출력한다. .bss의 마지막 NUL은 그대로 둔다.
.Lplot:
    mov [rbx + r13], al
    inc r13d
    cmp r13d, WIDTH
    jb .Lpixel
    mov rdi, rbx
    call puts@PLT
    inc r12d
    cmp r12d, HEIGHT
    jb .Lrow
    lea rdi, summary[rip]
    mov esi, r15d
    mov edx, WIDTH * HEIGHT
    mov ecx, LIMIT
    xor eax, eax
    call printf@PLT
    xor eax, eax
    jmp .Ldone
# 잘못된 인수는 표준 오류(fd=2)에 사용법을 쓰고 종료 코드 2를 반환한다.
.Lusage:
    mov rdx, [rbx]
    lea rsi, usage[rip]
    mov edi, 2
    xor eax, eax
    call dprintf@PLT
    mov eax, 2
# push와 역순으로 pop하여 호출자의 레지스터를 복구한다. eax는 main의 종료 코드다.
.Ldone:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
.size main, . - main

# xmm0, xmm1에 픽셀 좌표를 받아 |z| > 2가 되는 첫 회차를 반환한다.
# 한도까지 남은 점은 LIMIT + 1로 구별한다.
.type escape_time, @function
# 만델브로는 c=픽셀, z=0에서 시작한다. 줄리아는 z=픽셀, c=고정 상수에서 시작한다.
escape_time:
    test edi, edi
    jnz .Ljulia
    movapd xmm2, xmm0
    movapd xmm3, xmm1
    pxor xmm0, xmm0
    pxor xmm1, xmm1
    jmp .Linit
.Ljulia:
    movsd xmm2, julia_x[rip]
    movsd xmm3, julia_y[rip]
.Linit:
    xor eax, eax
# xmm4=x², xmm5=y²를 만든 뒤 xmm6에서 두 값을 합쳐 반지름 제곱을 비교한다.
.Literate:
    # z = x + yi, z' = x*x - y*y + Re(c) + (2*x*y + Im(c))i
    movapd xmm4, xmm0
    movapd xmm5, xmm1
    mulsd xmm4, xmm0
    mulsd xmm5, xmm1
    movapd xmm6, xmm4
    addsd xmm6, xmm5
    # 제곱근 없이 x²+y² > 4를 검사해 도주 여부를 판정한다.
    comisd xmm6, radius_squared[rip]
    ja .Lreturn
    inc eax
    cmp eax, LIMIT
    ja .Lreturn
    # 이전 z의 실수부와 허수부로 2xy를 구한다. 이전 제곱들은 xmm4/xmm5에 남아 있다.
    mulsd xmm1, xmm0
    addsd xmm1, xmm1
    addsd xmm1, xmm3
    subsd xmm4, xmm5
    addsd xmm4, xmm2
    movapd xmm0, xmm4
    jmp .Literate
.Lreturn:
    ret
.size escape_time, . - escape_time
# 링커에 실행 가능한 스택이 필요하지 않음을 알려 주는 메타데이터다.
.section .note.GNU-stack,"",@progbits
