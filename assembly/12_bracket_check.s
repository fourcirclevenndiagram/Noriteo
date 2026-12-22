# 표준 입력에서 (), [], {}의 짝과 중첩 순서를 확인한다.
# gcc assembly/12_bracket_check.s -o demo
# printf '%s\n' 'call({"key": [1, 2]})' | ./demo
# 작은따옴표와 큰따옴표 안에서는 괄호를 무시하고 역슬래시는 다음 바이트를 보호한다.
# 위치는 1부터 시작하는 바이트 번호다. 동시에 열린 괄호는 최대 4096개다.

# 읽는 법: GNU as의 Intel 문법으로, 보통 "명령어 목적지, 원본" 순서다.
# x86-64 Linux의 System V ABI: 정수/포인터 인수는 rdi, rsi, rdx, rcx, r8, r9 순서다.
# 일반 정수 반환값은 rax(eax), 실수 반환값은 xmm0에 놓인다.
# rbx와 r12~r15는 호출받은 함수가 보존해야 하며, 호출 전에 rsp는 16바이트 정렬을 맞춘다.
# rip 상대 주소 지정은 현재 명령어 위치를 기준으로 데이터의 주소를 구해 위치 독립 코드를 만든다.
# .L로 시작하는 레이블은 어셈블러 내부 분기 표지다. cmp/test 이후 jcc가 플래그를 읽어 분기한다.
# call printf@PLT처럼 외부 함수는 PLT를 통해 호출하며, 가변 인수 호출 전 AL에는 사용한 XMM 레지스터 수를 둔다.
.intel_syntax noprefix
.equ MAX_DEPTH, 4096

# 읽기 전용 데이터: 출력 형식, 테이블, 상수 등을 저장한다. .asciz는 끝에 NUL을 붙인다.
.section .rodata
ok_fmt:
    .asciz "Balanced: %lu pairs, max depth %lu\n"
unexpected_fmt:
    .asciz "Byte %lu: unexpected '%c'\n"
mismatch_fmt:
    .asciz "Byte %lu: got '%c', expected '%c' for opening at byte %lu\n"
unclosed_fmt:
    .asciz "End of input: expected '%c' for opening at byte %lu\n"
quote_fmt:
    .asciz "End of input: unclosed %c starting at byte %lu\n"
limit_fmt:
    .asciz "Byte %lu: nesting exceeds %u levels\n"
read_error:
    .asciz "bracket_check: failed to read stdin\n"
write_error:
    .asciz "bracket_check: failed to write stdout\n"

# 초기값이 0인 저장 공간. .skip으로 필요한 바이트 수만 예약한다.
.section .bss
.balign 8
positions:
    .skip MAX_DEPTH * 8
expected:
    .skip MAX_DEPTH
quote_start:
    .skip 8
pairs:
    .skip 8

# 이제 실제로 CPU가 실행할 명령어 영역이다.
.section .text
# main 심볼을 외부에 공개하여 C 런타임이 이 함수를 호출할 수 있게 한다.
.globl main
.type main, @function
# 스택 방식으로 마지막으로 연 괄호부터 먼저 닫도록 검사한다. 레지스터는 여러 getchar 호출 사이의 상태다.
main:
    push rbx
    push r12
    push r13
    push r14
    push r15
    xor ebx, ebx                   # 현재 중첩 깊이
    xor r12d, r12d                 # 원본에서 현재 바이트의 위치
    xor r13d, r13d                 # 열려 있는 따옴표 문자, 없으면 0
    xor r14d, r14d                 # 직전의 역슬래시 처리 여부
    xor r15d, r15d                 # 가장 깊었던 중첩

# getchar의 정수 반환값 -1(EOF)과 유효 바이트 0~255를 구분한다.
.Lread:
    call getchar@PLT
    cmp eax, -1
    je .Lend
    inc r12
    # 따옴표 안이라면 일반 괄호 분석을 건너뛰고 따옴표 및 이스케이프만 추적한다.
    test r13d, r13d
    jz .Lnormal
    test r14d, r14d
    jnz .Lescaped
    cmp al, 92
    je .Lescape
    cmp al, r13b
    jne .Lread
    xor r13d, r13d
    jmp .Lread
# 역슬래시로 다음 바이트가 이스케이프됨을 표시하여 이스케이프된 따옴표는 닫힘으로 계산하지 않는다.
.Lescape:
    mov r14d, 1
    jmp .Lread
.Lescaped:
    xor r14d, r14d
    jmp .Lread

# 따옴표 밖에서 열린 괄호, 닫힌 괄호, 여는 따옴표를 분기하여 처리한다.
.Lnormal:
    cmp al, 34
    je .Lquote
    cmp al, 39
    je .Lquote
    cmp al, '('
    je .Lround
    cmp al, '['
    je .Lsquare
    cmp al, '{'
    je .Lcurly
    cmp al, ')'
    je .Lclose
    cmp al, ']'
    je .Lclose
    cmp al, '}'
    je .Lclose
    jmp .Lread

.Lquote:
    mov r13d, eax
    mov [rip + quote_start], r12
    jmp .Lread

    # 여는 괄호 대신 기대하는 닫는 괄호를 저장해 비교를 단순화한다.
.Lround:
    mov al, ')'
    jmp .Lpush
.Lsquare:
    mov al, ']'
    jmp .Lpush
.Lcurly:
    mov al, '}'
# 스택의 현재 깊이 ebx를 인덱스로 기대 문자와 열린 위치를 넣고 깊이를 증가시킨다.
.Lpush:
    # 고정 크기 배열이므로 스택이 가득 찼는지 쓰기 전에 반드시 검사한다.
    cmp ebx, MAX_DEPTH
    jae .Llimit
    lea rdx, [rip + expected]
    mov [rdx + rbx], al
    lea rdx, [rip + positions]
    mov [rdx + rbx * 8], r12
    inc ebx
    cmp r15d, ebx
    cmovb r15d, ebx
    jmp .Lread

# 스택이 비어 있으면 여는 괄호가 없는 오류다. 아니면 맨 위의 기대 문자와 입력을 비교한다.
.Lclose:
    test ebx, ebx
    jz .Lunexpected
    dec ebx
    lea rdx, [rip + expected]
    movzx r8d, byte ptr [rdx + rbx]
    cmp al, r8b
    jne .Lmismatch
    inc qword ptr [rip + pairs]
    jmp .Lread

# EOF에서 따옴표나 괄호가 미완성인지 확인한 후 성공 통계를 출력한다.
.Lend:
    mov rdi, [rip + stdin]
    call ferror@PLT
    test eax, eax
    jnz .Lread_failed
    test r13d, r13d
    jnz .Lopen_quote
    test ebx, ebx
    jnz .Lopen_bracket
    lea rdi, [rip + ok_fmt]
    mov rsi, [rip + pairs]
    mov rdx, r15
    xor eax, eax
    call printf@PLT
    test eax, eax
    js .Lwrite_failed
    mov rdi, [rip + stdout]
    call fflush@PLT
    test eax, eax
    jz .Lreturn
.Lwrite_failed:
    lea rdi, [rip + write_error]
    jmp .Lio_error
.Lread_failed:
    lea rdi, [rip + read_error]
.Lio_error:
    mov rsi, [rip + stderr]
    call fputs@PLT
    mov eax, 2
    jmp .Lreturn

.Lopen_quote:
    lea rsi, [rip + quote_fmt]
    mov edx, r13d
    mov rcx, [rip + quote_start]
    jmp .Linvalid
# 스택 마지막 위치를 복원해 어느 위치에서 연 괄호가 남았는지 알려 준다.
.Lopen_bracket:
    dec ebx
    lea rsi, [rip + unclosed_fmt]
    lea rdx, [rip + expected]
    movzx edx, byte ptr [rdx + rbx]
    lea rcx, [rip + positions]
    mov rcx, [rcx + rbx * 8]
    jmp .Linvalid
.Lunexpected:
    lea rsi, [rip + unexpected_fmt]
    mov rdx, r12
    mov ecx, eax
    jmp .Linvalid
# 기대 닫는 문자(r8d), 불일치 위치와 열린 위치를 각각 전달해 정확한 오류 원인을 출력한다.
.Lmismatch:
    lea rsi, [rip + mismatch_fmt]
    mov rdx, r12
    mov ecx, eax
    lea r9, [rip + positions]
    mov r9, [r9 + rbx * 8]
.Linvalid:
    mov ebx, 1
    jmp .Lreport
# 문법 오류에는 코드 1, I/O 또는 깊이 초과에는 코드 2를 사용한다.
.Llimit:
    lea rsi, [rip + limit_fmt]
    mov rdx, r12
    mov ecx, MAX_DEPTH
    mov ebx, 2
.Lreport:
    mov rdi, [rip + stderr]
    xor eax, eax
    call fprintf@PLT
    mov eax, ebx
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
