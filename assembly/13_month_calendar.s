# 그레고리력의 연도와 월을 받아 일요일부터 시작하는 달력을 그린다.
# 빌드  gcc assembly/13_month_calendar.s -o demo
# 실행  ./demo [연도 월]   연도 1~9999, 월 1~12, 기본값 2024년 2월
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
months:
    .ascii "JanFebMarAprMayJunJulAugSepOctNovDec"
lengths:
    .byte 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31
title:
    .asciz "%.3s %04u\n Su Mo Tu We Th Fr Sa\n"
indent:
    .asciz "%*s"
empty:
    .asciz ""
day_format:
    .asciz "%3u"
usage:
    .asciz "Usage: %s [YEAR MONTH]  (YEAR 1..9999, MONTH 1..12)\n"

# 이제 실제로 CPU가 실행할 명령어 영역이다.
.text
# main 심볼을 외부에 공개하여 C 런타임이 이 함수를 호출할 수 있게 한다.
.globl main
.type main, @function
# rbx는 argv, r12d는 연도, r13d는 월 인덱스, r14d는 요일 계산용 합계, r15d는 해당 월의 일수다.
main:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rsi
    mov r12d, 2024
    mov r13d, 2
    cmp edi, 1
    je .Ldate
    cmp edi, 3
    jne .Lusage
    mov rdi, [rbx + 8]
    mov esi, 9999
    # 문자열을 1부터 상한까지의 정수로 읽는다. 0 반환은 유효하지 않은 인수다.
    call parse_positive
    test eax, eax
    jz .Lusage
    mov r12d, eax
    mov rdi, [rbx + 16]
    mov esi, 12
    call parse_positive
    test eax, eax
    jz .Lusage
    mov r13d, eax

# 3바이트 고정 길이의 월 이름 테이블에서 이름을 찾고 출력한다. %.3s라 NUL이 필요 없다.
.Ldate:
    dec r13d                        # 월은 내부에서 0부터 센다.
    lea rdi, [rip + title]
    lea rsi, [rip + months]
    imul eax, r13d, 3
    add rsi, rax
    mov edx, r12d
    xor eax, eax
    call printf@PLT

    # 1년 1월 1일은 월요일(1). 평년은 한 칸, 윤년은 두 칸씩 밀린다.
    # 전년도까지의 윤년 수는 y/4 - y/100 + y/400 이다.
    mov r14d, r12d
    lea eax, [r12 - 1]
    mov ecx, eax
    shr ecx, 2
    add r14d, ecx
    xor edx, edx
    mov ecx, 100
    # edx:eax를 100으로 나누어 몫을 구하고, 그 몫을 4로 나누면 전년까지의 400년 단위 횟수가 된다.
    div ecx
    sub r14d, eax
    shr eax, 2
    add r14d, eax

    # 올해 2월에 더할 하루를 계산한다. 1900년은 평년, 2000년은 윤년이다.
    xor r8d, r8d
    # 하위 2비트가 0이면 4의 배수이다. 100년 단위에는 400년 조건을 추가로 검사해야 한다.
    test r12d, 3
    jnz .Lmonths
    mov eax, r12d
    xor edx, edx
    div ecx
    test edx, edx
    jnz .Lleap
    test eax, 3
    jnz .Lmonths
.Lleap:
    inc r8d

# 선택 월 앞의 월별 일수를 요일 합계에 넣고 윤년 2월에만 하루를 추가한다.
.Lmonths:
    lea rsi, [rip + lengths]
    xor ecx, ecx
.Lsum:
    movzx r15d, byte ptr [rsi + rcx]
    cmp ecx, 1
    jne .Lcheck_month
    add r15d, r8d
.Lcheck_month:
    cmp ecx, r13d
    je .Lweekday
    add r14d, r15d
    inc ecx
    jmp .Lsum

# 누적 일수를 7로 나눈 나머지가 선택 월 1일의 요일 번호다. 일요일은 0이다.
.Lweekday:
    mov eax, r14d
    xor edx, edx
    mov ecx, 7
    div ecx
    mov r14d, edx
    # 한 날짜가 3칸을 차지하므로 시작 요일에 3을 곱한 공백을 먼저 출력한다.
    imul esi, edx, 3
    lea rdi, [rip + indent]
    lea rdx, [rip + empty]
    xor eax, eax
    call printf@PLT

    mov ebx, 1
# ebx의 날짜부터 출력하고 요일을 1씩 증가시킨다. 토요일 다음에는 줄바꿈한다.
.Ldays:
    lea rdi, [rip + day_format]
    mov esi, ebx
    xor eax, eax
    call printf@PLT
    inc r14d
    cmp r14d, 7
    je .Lnewline
    cmp ebx, r15d
    jne .Lnext
.Lnewline:
    mov edi, 10
    call putchar@PLT
    xor r14d, r14d
.Lnext:
    inc ebx
    cmp ebx, r15d
    jbe .Ldays
    xor eax, eax
    jmp .Lreturn

.Lusage:
    mov rax, [rip + stderr@GOTPCREL]
    mov rdi, [rax]
    lea rsi, [rip + usage]
    mov rdx, [rbx]
    xor eax, eax
    call fprintf@PLT
    mov eax, 2
.Lreturn:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
.size main, .-main

# rdi는 입력 문자열, esi는 상한. 빈 문자열과 범위 밖의 값은 0을 반환한다.
.type parse_positive, @function
# 숫자 외 문자가 있는지, 누적값이 상한 이하인지 각 자리마다 확인한다.
parse_positive:
    xor eax, eax
.Ldigit:
    movzx edx, byte ptr [rdi]
    test edx, edx
    jz .Lparsed
    sub edx, '0'
    cmp edx, 9
    ja .Linvalid
    imul eax, eax, 10
    add eax, edx
    cmp eax, esi
    ja .Linvalid
    inc rdi
    jmp .Ldigit
.Linvalid:
    xor eax, eax
.Lparsed:
    ret
.size parse_positive, .-parse_positive

# 링커에 실행 가능한 스택이 필요하지 않음을 알려 주는 메타데이터다.
.section .note.GNU-stack,"",@progbits
