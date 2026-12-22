# 10진수를 로마 숫자로 바꾸고 각 기호의 값이 더해지는 과정을 보여 준다.
# 빌드  gcc assembly/14_roman_numerals.s -o demo
# 실행  ./demo [정수]   1~3999 사이의 10진수, 기본값 1994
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
# 큰 값부터 검사한다. 900을 500보다 앞에 두어 DCCCC 대신 CM을 선택한다.
values:
    .word 1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1
# 기호마다 두 바이트를 배정한다. 한 글자 기호의 둘째 바이트는 0이다.
symbols:
    .ascii "M\0", "CM", "D\0", "CD", "C\0", "XC", "L\0"
    .ascii "XL", "X\0", "IX", "V\0", "IV", "I\0"
equation:
    .asciz "%u = %s\n%u = "
term:
    .asciz "%u%s"
plus:
    .asciz " + "
newline:
    .asciz "\n"
usage:
    .asciz "Usage: %s [NUMBER]  (decimal digits, 1..3999)\n"

# 이제 실제로 CPU가 실행할 명령어 영역이다.
.text
# main 심볼을 외부에 공개하여 C 런타임이 이 함수를 호출할 수 있게 한다.
.globl main
.type main, @function
# ebx에 원래 수를 보존한다. rsp부터 16바이트 영역은 문자열, rsp+16부터는 선택 항 값 배열이다.
main:
    push rbx
    push r12
    push r13
    # 가장 긴 표기는 3888의 MMMDCCCLXXXVIII이다.
    # 앞 16바이트에는 문자열을, 뒤 32바이트에는 각 항의 16비트 값을 둔다.
    sub rsp, 48
    mov ebx, 1994
    cmp edi, 1
    je .Lconvert
    cmp edi, 2
    jne .Lusage
    mov rdi, [rsi + 8]
    xor ebx, ebx
# 문자열을 10진 정수로 만들며 3999를 넘거나 숫자가 아닌 경우 사용법으로 분기한다.
.Lread:
    movzx eax, byte ptr [rdi]
    test eax, eax
    jz .Lchecked
    sub eax, '0'
    cmp eax, 9
    ja .Lusage
    imul ebx, ebx, 10
    add ebx, eax
    cmp ebx, 3999
    ja .Lusage
    inc rdi
    jmp .Lread
.Lchecked:
    test ebx, ebx
    jz .Lusage

# 입력값, 출력 문자열 주소, 항 배열 주소를 전달해 그리디 변환을 시작한다.
.Lconvert:
    mov edi, ebx
    mov rsi, rsp
    lea rdx, [rsp + 16]
    call to_roman
    mov r12d, eax

    lea rdi, [rip + equation]
    mov esi, ebx
    mov rdx, rsp
    mov ecx, ebx
    xor eax, eax
    call printf@PLT

    xor r13d, r13d
# 변환할 때 저장한 항의 값을 순서대로 출력해 실제로 합이 원래 수가 되는 것을 보여 준다.
.Lsum:
    movzx esi, word ptr [rsp + 16 + r13*2]
    inc r13d
    lea rdx, [rip + plus]
    lea rax, [rip + newline]
    cmp r13d, r12d
    # 마지막 항 뒤에는 더하기 기호가 아니라 줄바꿈 포인터를 선택한다.
    cmove rdx, rax
    lea rdi, [rip + term]
    xor eax, eax
    call printf@PLT
    cmp r13d, r12d
    jb .Lsum
    xor eax, eax
    jmp .Ldone

.Lusage:
    mov rdx, [rsi]
    mov rax, [rip + stderr@GOTPCREL]
    mov rdi, [rax]
    lea rsi, [rip + usage]
    xor eax, eax
    call fprintf@PLT
    mov eax, 2
.Ldone:
    add rsp, 48
    pop r13
    pop r12
    pop rbx
    ret
.size main, .-main

# edi에 남은 수, rsi에 출력 위치, rdx에 항 배열을 받는다.
# eax로 항 개수를 돌려준다. 기호 길이가 1 또는 2이므로 글자 수와 구분한다.
.type to_roman, @function
# 내림차순으로 정렬된 고정 값과 대응 기호 테이블을 함께 읽는다. 남은 수가 0이 될 때까지 최대 항을 뺀다.
to_roman:
    lea r8, [rip + values]
    lea r9, [rip + symbols]
    xor eax, eax
    xor ecx, ecx
# word ptr은 2바이트를 읽는다. 값이 현재 남은 수 이하라면 선택하여 항 배열과 문자열에 기록한다.
.Lcandidate:
    movzx r10d, word ptr [r8 + rcx*2]
    cmp edi, r10d
    jb .Lsmaller
    sub edi, r10d
    mov word ptr [rdx + rax*2], r10w
    inc eax
    movzx r11d, word ptr [r9 + rcx*2]
    mov [rsi], r11b
    inc rsi
    # 기호의 첫 글자는 하위 8비트, 두 번째 글자는 다음 8비트다. 두 번째가 NUL이면 기록하지 않는다.
    shr r11d, 8
    jz .Lremaining
    mov [rsi], r11b
    inc rsi
.Lremaining:
    test edi, edi
    jnz .Lcandidate
    mov byte ptr [rsi], 0
    ret
# 현재 값이 너무 크면 다음으로 작은 기호를 시도한다. 1은 항상 마지막 선택지다.
.Lsmaller:
    inc ecx
    jmp .Lcandidate
.size to_roman, .-to_roman

# 링커에 실행 가능한 스택이 필요하지 않음을 알려 주는 메타데이터다.
.section .note.GNU-stack,"",@progbits
