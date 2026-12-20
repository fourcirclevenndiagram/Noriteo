# 표준 입력에서 줄 수, 단어 수, 바이트 수와 최장 길이를 센다.
# gcc assembly/09_word_stats.s -o demo
# printf 'one two\nthree' | ./demo
# 단어는 ASCII 공백 6종으로 나눈다. 줄 길이에는 LF만 제외한다.
# lines는 LF 개수이고 records는 개행 없이 끝난 마지막 줄도 포함한다.

.intel_syntax noprefix
.equ BLOCK_SIZE, 4096

.section .rodata
counts_fmt:
    .asciz "lines   %lu\nrecords %lu\nwords   %lu\nbytes   %lu\n"
lengths_fmt:
    .asciz "longest line (bytes) %lu\nlongest word (bytes) %lu\n"
read_error:
    .asciz "word_stats: failed to read stdin\n"
write_error:
    .asciz "word_stats: failed to write stdout\n"

.section .bss
.balign 16
buffer:
    .skip BLOCK_SIZE
current_line:
    .skip 8
longest_line:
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

    xor r12d, r12d                 # LF 개수
    xor r13d, r13d                 # 단어 개수
    xor r14d, r14d                 # 읽은 바이트 수
    xor r15d, r15d                 # 현재 단어 길이
    xor ebx, ebx                   # 최장 단어 길이

.Lread:
    lea rdi, [rip + buffer]
    mov esi, 1
    mov edx, BLOCK_SIZE
    mov rcx, [rip + stdin]
    call fread@PLT
    test rax, rax
    jz .Lend
    add r14, rax
    lea rsi, [rip + buffer]
    lea rdi, [rsi + rax]
    mov r8, [rip + current_line]
    mov r9, [rip + longest_line]

.Lscan:
    movzx eax, byte ptr [rsi]
    inc rsi
    cmp al, 10
    je .Lnewline
    inc r8
    cmp al, ' '
    je .Lseparator
    # 탭, LF, 수직 탭, 폼 피드, CR은 9부터 13까지 연속이다.
    sub eax, 9
    cmp eax, 4
    jbe .Lseparator

    # 단어가 두 버퍼에 걸쳐도 첫 바이트에서만 개수를 증가시킨다.
    test r15, r15
    jnz .Lextend
    inc r13
.Lextend:
    inc r15
    jmp .Lnext

.Lnewline:
    inc r12
    cmp r9, r8
    cmovb r9, r8
    xor r8d, r8d
.Lseparator:
    cmp rbx, r15
    cmovb rbx, r15
    xor r15d, r15d
.Lnext:
    cmp rsi, rdi
    jb .Lscan
    mov [rip + current_line], r8
    mov [rip + longest_line], r9
    jmp .Lread

.Lend:
    mov rdi, [rip + stdin]
    call ferror@PLT
    test eax, eax
    jnz .Lread_failed

    # 공백이나 LF가 나오지 않은 채 끝난 단어와 줄을 마무리한다.
    cmp rbx, r15
    cmovb rbx, r15
    mov r15, [rip + longest_line]
    mov rax, [rip + current_line]
    cmp r15, rax
    cmovb r15, rax
    xor edx, edx
    test rax, rax
    setne dl
    add rdx, r12

    lea rdi, [rip + counts_fmt]
    mov rsi, r12
    mov rcx, r13
    mov r8, r14
    xor eax, eax
    call printf@PLT
    test eax, eax
    js .Lwrite_failed
    lea rdi, [rip + lengths_fmt]
    mov rsi, r15
    mov rdx, rbx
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

.section .note.GNU-stack,"",@progbits
