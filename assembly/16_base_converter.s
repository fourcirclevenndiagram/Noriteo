# 부호 없는 64비트 정수를 2진수, 8진수, 16진수로 바꾼다.
# 빌드  gcc assembly/16_base_converter.s -o demo
# 실행  ./demo [정수]   0~18446744073709551615 사이의 10진수, 기본값 2026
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
digits:
    .ascii "0123456789ABCDEF"
decimal:
    .asciz "Decimal       %lu\n"
binary:
    .asciz "Binary        0b%s\n"
octal:
    .asciz "Octal         0o%s\n"
hexadecimal:
    .asciz "Hexadecimal   0x%s\n"
bits:
    .asciz "Binary digits %u\nSet bits      %u\n"
usage:
    .asciz "Usage: %s [NUMBER]  (decimal digits, 0..18446744073709551615)\n"

# 이제 실제로 CPU가 실행할 명령어 영역이다.
.text
# main 심볼을 외부에 공개하여 C 런타임이 이 함수를 호출할 수 있게 한다.
.globl main
.type main, @function
# rbx에 64비트 변환 대상 값을 보존하고 스택에 변환 문자열의 임시 저장소를 만든다.
main:
    push rbx
    # 최장 출력은 이진수 64자리와 끝의 NUL 문자다. 호출 시 16바이트 정렬을 유지한다.
    sub rsp, 80
    mov ebx, 2026
    cmp edi, 1
    je .Ldisplay
    cmp edi, 2
    jne .Lusage
    mov rdi, [rsi + 8]
    # 반환값 rax에 값, CF에 오류 상태를 받는다. 바로 뒤의 jc가 캐리 플래그를 검사한다.
    call parse_u64
    jc .Lusage
    mov rbx, rax

# 한 숫자에 대해 진법별로 format_digits를 호출하고 각 접두사와 출력 문자열을 printf로 보여 준다.
.Ldisplay:
    lea rdi, [rip + decimal]
    mov rsi, rbx
    xor eax, eax
    call printf@PLT

    mov rdi, rbx
    lea rsi, [rsp + 64]
    # 2진수 한 자리는 1비트, 8진수는 3비트, 16진수는 4비트에 해당한다.
    mov ecx, 1
    call format_digits
    mov rsi, rax
    lea rdi, [rip + binary]
    xor eax, eax
    call printf@PLT

    mov rdi, rbx
    lea rsi, [rsp + 64]
    mov ecx, 3
    call format_digits
    mov rsi, rax
    lea rdi, [rip + octal]
    xor eax, eax
    call printf@PLT

    mov rdi, rbx
    lea rsi, [rsp + 64]
    mov ecx, 4
    call format_digits
    mov rsi, rax
    lea rdi, [rip + hexadecimal]
    xor eax, eax
    call printf@PLT

    # 매번 최하위 비트를 캐리에 옮겨 1의 개수를 센다. 0도 한 자리로 표시한다.
    xor esi, esi
    xor edx, edx
# shr가 기존 최하위 비트를 CF로 옮기고 adc가 그 비트를 1의 수에 더한다.
.Lcount:
    inc esi
    shr rbx, 1
    adc edx, 0
    test rbx, rbx
    jnz .Lcount
    lea rdi, [rip + bits]
    xor eax, eax
    call printf@PLT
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
    add rsp, 80
    pop rbx
    ret
.size main, .-main

# rdi에서 10진수를 읽는다. 결과는 rax, 빈 문자열이나 범위 오류는 CF=1이다.
# 호출자가 오류 메시지에 쓸 argv 포인터(rsi)는 그대로 둔다.
.type parse_u64, @function
# 10진 문자열을 반복 곱셈/덧셈으로 읽는다. 64비트 정수의 최대값 초과 여부를 CF로 검증한다.
parse_u64:
    cmp byte ptr [rdi], 0
    je .Linvalid
    xor eax, eax
    mov r8d, 10
.Lread:
    movzx ecx, byte ptr [rdi]
    sub ecx, '0'
    cmp ecx, 9
    ja .Linvalid
    # 부호 없는 곱은 rdx:rax를 만들며 상위 워드가 0이 아니면 넘침이다. 다음 덧셈도 CF를 검사한다.
    mul r8                         # 곱의 상위 64비트가 0이 아니면 CF가 설정된다.
    jc .Linvalid
    add rax, rcx
    jc .Linvalid
    inc rdi
    cmp byte ptr [rdi], 0
    jne .Lread
    clc
    ret
# stc로 CF를 설정하여 호출자에게 오류를 표시한다. 성공 시 clc로 지운다.
.Linvalid:
    stc
    ret
.size parse_u64, .-parse_u64

# rdi에 값, rsi에 끝 문자 위치, cl에 한 자리의 비트 수를 받는다.
# 낮은 자리부터 거꾸로 기록하고 rax로 첫 글자의 주소를 돌려준다.
.type format_digits, @function
# 하위 비트부터 추출하고 출력 문자열 주소를 한 칸씩 감소시켜 역순 저장한다.
format_digits:
    lea r8, [rip + digits]
    mov r9d, 1
    shl r9d, cl
    dec r9d                        # 2진수는 1, 8진수는 7, 16진수는 15
    mov rax, rsi
    mov byte ptr [rax], 0
# 마스크로 현재 진법의 가장 낮은 자릿값을 얻고 문자로 치환한 뒤 남은 값을 시프트한다.
.Lextract:
    mov edx, edi
    and edx, r9d
    mov dl, [r8 + rdx]
    dec rax
    mov [rax], dl
    shr rdi, cl
    jnz .Lextract
    ret
.size format_digits, .-format_digits

# 링커에 실행 가능한 스택이 필요하지 않음을 알려 주는 메타데이터다.
.section .note.GNU-stack,"",@progbits
