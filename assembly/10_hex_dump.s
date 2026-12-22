# 표준 입력의 바이트를 16개씩 묶어 오프셋, 16진수, ASCII로 출력한다.
# gcc assembly/10_hex_dump.s -o demo
# printf 'A\000B\377\n' | ./demo
# 오프셋은 0부터 시작한다. 마지막 행은 전체 바이트 수의 16진 표기다.

# 읽는 법: GNU as의 Intel 문법으로, 보통 "명령어 목적지, 원본" 순서다.
# x86-64 Linux의 System V ABI: 정수/포인터 인수는 rdi, rsi, rdx, rcx, r8, r9 순서다.
# 일반 정수 반환값은 rax(eax), 실수 반환값은 xmm0에 놓인다.
# rbx와 r12~r15는 호출받은 함수가 보존해야 하며, 호출 전에 rsp는 16바이트 정렬을 맞춘다.
# rip 상대 주소 지정은 현재 명령어 위치를 기준으로 데이터의 주소를 구해 위치 독립 코드를 만든다.
# .L로 시작하는 레이블은 어셈블러 내부 분기 표지다. cmp/test 이후 jcc가 플래그를 읽어 분기한다.
# call printf@PLT처럼 외부 함수는 PLT를 통해 호출하며, 가변 인수 호출 전 AL에는 사용한 XMM 레지스터 수를 둔다.
.intel_syntax noprefix
.equ ROW_SIZE, 16
.equ HEX_WIDTH, 48                # 16개 값 + 공백 15개 + 중앙 공백

# 읽기 전용 데이터: 출력 형식, 테이블, 상수 등을 저장한다. .asciz는 끝에 NUL을 붙인다.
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

# 초기값이 0인 저장 공간. .skip으로 필요한 바이트 수만 예약한다.
.section .bss
.balign 16
raw:
    .skip ROW_SIZE
hex:
    .skip HEX_WIDTH + 1
printable:
    .skip ROW_SIZE + 1

# 이제 실제로 CPU가 실행할 명령어 영역이다.
.section .text
# main 심볼을 외부에 공개하여 C 런타임이 이 함수를 호출할 수 있게 한다.
.globl main
.type main, @function
# rbx=16바이트 원본 버퍼, r12=누적 오프셋, r13=이번 읽기에 성공한 바이트 수다.
main:
    push rbx
    push r12
    push r13
    xor r12d, r12d                 # 행의 시작 오프셋
    lea rbx, [rip + raw]

# fread로 최대 ROW_SIZE만큼 읽고 실제 길이를 보존한 뒤 표시용 두 문자열을 만든다.
.Lread:
    mov rdi, rbx
    mov esi, 1
    mov edx, ROW_SIZE
    mov rcx, [rip + stdin]
    call fread@PLT
    test rax, rax
    jz .Lend
    # 마지막 행은 16보다 짧을 수 있으므로 실제 길이로 표시하고 오프셋을 갱신한다.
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

# EOF와 오류를 구별한 후 전체 길이를 16진수로 한 번 더 출력한다.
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
# r8=16진 문자 테이블, r9=현재 hex 출력 위치, r10=ASCII 버퍼, r11=hex 출력 끝이다.
format_row:
    lea r8, [rip + digits]
    lea r9, [rip + hex]
    lea r10, [rip + printable]
    lea r11, [r9 + HEX_WIDTH]
    xor ecx, ecx
# 바이트 사이에는 공백 하나, 8번째와 9번째 값 사이에는 추가 공백 하나를 넣는다.
.Lbyte:
    test ecx, ecx
    jz .Lconvert
    mov byte ptr [r9], ' '
    inc r9
    cmp ecx, ROW_SIZE / 2
    jne .Lconvert
    mov byte ptr [r9], ' '
    inc r9

# 한 바이트를 상위 4비트와 하위 4비트로 쪼개 각각 0~15의 문자 테이블 인덱스를 구한다.
.Lconvert:
    movzx eax, byte ptr [rdi + rcx]
    mov edx, eax
    shr edx, 4
    mov dl, [r8 + rdx]
    mov [r9], dl
    mov edx, eax
    # 하위 4비트만 유지하는 비트 마스크다. 상위 4비트는 앞에서 shr 4로 이미 구했다.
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
# 화면에 표시할 ASCII 문자(또는 점)를 저장하고 읽어 온 모든 바이트를 처리할 때까지 반복한다.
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
    # 남은 16진수 출력 칸을 공백으로 채워 실제 길이가 짧아도 오른쪽 ASCII 열이 정렬되게 한다.
    rep stosb
    mov byte ptr [rdi], 0
    ret
.size format_row, .-format_row

# 링커에 실행 가능한 스택이 필요하지 않음을 알려 주는 메타데이터다.
.section .note.GNU-stack,"",@progbits
