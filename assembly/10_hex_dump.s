# 표준 입력의 바이트를 16개씩 묶어 오프셋, 16진수, ASCII로 출력한다.
# gcc assembly/10_hex_dump.s -o demo
# printf 'A\000B\377\n' | ./demo
# 오프셋은 0부터 시작한다. 마지막 행은 전체 바이트 수의 16진 표기다.

.intel_syntax noprefix
.equ ROW_SIZE, 16
.equ HEX_WIDTH, 48                # 16개 값 + 공백 15개 + 중앙 공백

.section .rodata
digits:
    .ascii "0123456789abcdef"
row_fmt:
    .asciz "%016lx  %s  |%s|\n"
end_fmt:
    .asciz "%016lx\n"
read_error:
    .asciz "hex_dump: failed to read stdin\n"
write_error:
    .asciz "hex_dump: failed to write stdout\n"

.section .bss
.balign 16
raw:
    .skip ROW_SIZE
hex:
    .skip HEX_WIDTH + 1
printable:
    .skip ROW_SIZE + 1

.section .text
.globl main
.type main, @function
main:
    push rbx
    push r12
    push r13
    xor r12d, r12d                 # 행의 시작 오프셋
    lea rbx, [rip + raw]

.Lread:
    mov rdi, rbx
    mov esi, 1
    mov edx, ROW_SIZE
    mov rcx, [rip + stdin]
    call fread@PLT
    test rax, rax
    jz .Lend
    mov r13, rax

    mov rdi, rbx
    mov rsi, r13
    call format_row
    lea rdi, [rip + row_fmt]
    mov rsi, r12
    lea rdx, [rip + hex]
    lea rcx, [rip + printable]
    xor eax, eax
    call printf@PLT
    test eax, eax
    js .Lwrite_failed
    add r12, r13
    jmp .Lread

.Lend:
    mov rdi, [rip + stdin]
    call ferror@PLT
    test eax, eax
    jnz .Lread_failed
    lea rdi, [rip + end_fmt]
    mov rsi, r12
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
    pop r13
    pop r12
    pop rbx
    ret
.size main, .-main

# rdi는 읽은 데이터의 주소이고 rsi는 이번 행의 실제 바이트 수다.
# 두 출력 문자열은 별도 버퍼에 기록하므로 원본의 NUL도 보존된다.
.type format_row, @function
format_row:
    lea r8, [rip + digits]
    lea r9, [rip + hex]
    lea r10, [rip + printable]
    lea r11, [r9 + HEX_WIDTH]
    xor ecx, ecx
.Lbyte:
    test ecx, ecx
    jz .Lconvert
    mov byte ptr [r9], ' '
    inc r9
    cmp ecx, ROW_SIZE / 2
    jne .Lconvert
    mov byte ptr [r9], ' '
    inc r9

.Lconvert:
    movzx eax, byte ptr [rdi + rcx]
    mov edx, eax
    shr edx, 4
    mov dl, [r8 + rdx]
    mov [r9], dl
    mov edx, eax
    and edx, 15
    mov dl, [r8 + rdx]
    mov [r9 + 1], dl
    add r9, 2

    # 제어 문자나 비 ASCII 바이트가 터미널에 직접 전달되지 않게 한다.
    cmp al, 32
    jb .Ldot
    cmp al, 126
    jbe .Lstore
.Ldot:
    mov al, '.'
.Lstore:
    mov [r10 + rcx], al
    inc rcx
    cmp rcx, rsi
    jb .Lbyte
    mov byte ptr [r10 + rcx], 0

    # 마지막 짧은 행도 ASCII 영역이 같은 열에 오도록 맞춘다.
    mov rdi, r9
    mov rcx, r11
    sub rcx, r9
    mov al, ' '
    rep stosb
    mov byte ptr [rdi], 0
    ret
.size format_row, .-format_row

.section .note.GNU-stack,"",@progbits
