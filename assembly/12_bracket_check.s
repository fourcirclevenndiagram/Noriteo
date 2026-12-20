# 표준 입력에서 (), [], {}의 짝과 중첩 순서를 확인한다.
# gcc assembly/12_bracket_check.s -o demo
# printf '%s\n' 'call({"key": [1, 2]})' | ./demo
# 작은따옴표와 큰따옴표 안에서는 괄호를 무시하고 역슬래시는 다음 바이트를 보호한다.
# 위치는 1부터 시작하는 바이트 번호다. 동시에 열린 괄호는 최대 4096개다.

.intel_syntax noprefix
.equ MAX_DEPTH, 4096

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

.section .text
.globl main
.type main, @function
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

.Lread:
    call getchar@PLT
    cmp eax, -1
    je .Lend
    inc r12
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
.Lescape:
    mov r14d, 1
    jmp .Lread
.Lescaped:
    xor r14d, r14d
    jmp .Lread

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
.Lpush:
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
.Lmismatch:
    lea rsi, [rip + mismatch_fmt]
    mov rdx, r12
    mov ecx, eax
    lea r9, [rip + positions]
    mov r9, [r9 + rbx * 8]
.Linvalid:
    mov ebx, 1
    jmp .Lreport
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

.section .note.GNU-stack,"",@progbits
