# 표준 입력에서 줄 수, 단어 수, 바이트 수와 최장 길이를 센다.
# gcc assembly/09_word_stats.s -o demo
# printf 'one two\nthree' | ./demo
# 단어는 ASCII 공백 6종으로 나눈다. 줄 길이에는 LF만 제외한다.
# lines는 LF 개수이고 records는 개행 없이 끝난 마지막 줄도 포함한다.

# 읽는 법: GNU as의 Intel 문법으로, 보통 "명령어 목적지, 원본" 순서다.
# x86-64 Linux의 System V ABI: 정수/포인터 인수는 rdi, rsi, rdx, rcx, r8, r9 순서다.
# 일반 정수 반환값은 rax(eax), 실수 반환값은 xmm0에 놓인다.
# rbx와 r12~r15는 호출받은 함수가 보존해야 하며, 호출 전에 rsp는 16바이트 정렬을 맞춘다.
# rip 상대 주소 지정은 현재 명령어 위치를 기준으로 데이터의 주소를 구해 위치 독립 코드를 만든다.
# .L로 시작하는 레이블은 어셈블러 내부 분기 표지다. cmp/test 이후 jcc가 플래그를 읽어 분기한다.
# call printf@PLT처럼 외부 함수는 PLT를 통해 호출하며, 가변 인수 호출 전 AL에는 사용한 XMM 레지스터 수를 둔다.
.intel_syntax noprefix
.equ BLOCK_SIZE, 4096

# 읽기 전용 데이터: 출력 형식, 테이블, 상수 등을 저장한다. .asciz는 끝에 NUL을 붙인다.
.section .rodata
counts_fmt:
    .asciz "lines   %lu\nrecords %lu\nwords   %lu\nbytes   %lu\n"
lengths_fmt:
    .asciz "longest line (bytes) %lu\nlongest word (bytes) %lu\n"
read_error:
    .asciz "word_stats: failed to read stdin\n"
write_error:
    .asciz "word_stats: failed to write stdout\n"

# 초기값이 0인 저장 공간. .skip으로 필요한 바이트 수만 예약한다.
.section .bss
.balign 16
buffer:
    .skip BLOCK_SIZE
current_line:
    .skip 8
longest_line:
    .skip 8

# 이제 실제로 CPU가 실행할 명령어 영역이다.
.section .text
# main 심볼을 외부에 공개하여 C 런타임이 이 함수를 호출할 수 있게 한다.
.globl main
.type main, @function
# 여러 번의 fread/printf 호출 사이 통계를 보존하려고 주요 카운터에 callee-saved 레지스터를 쓴다.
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

# fread(buffer, 1, BLOCK_SIZE, stdin); 실제로 얻은 바이트 수는 rax로 반환된다.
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
    # rsi는 버퍼 시작, rdi는 읽어 온 데이터의 끝 다음 위치다. 이 경계를 넘지 않고 스캔한다.
    lea rdi, [rsi + rax]
    mov r8, [rip + current_line]
    mov r9, [rip + longest_line]

# ASCII 바이트마다 개행 여부와 공백 여부를 검사하고 줄/단어의 현재 길이를 갱신한다.
.Lscan:
    movzx eax, byte ptr [rsi]
    inc rsi
    cmp al, 10
    je .Lnewline
    inc r8
    cmp al, ' '
    je .Lseparator
    # 탭, LF, 수직 탭, 폼 피드, CR은 9부터 13까지 연속이다.
    # 부호 없는 jbe로 9~13인지 검사한다. 9보다 작은 입력은 뺄셈 결과가 매우 큰 값으로 나타나 제외된다.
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

# 줄바꿈을 만나면 줄 수를 증가시키고 최장 길이를 갱신한 다음 현재 줄 길이를 0으로 초기화한다.
.Lnewline:
    inc r12
    cmp r9, r8
    cmovb r9, r8
    xor r8d, r8d
# 공백류는 단어의 끝이다. r15를 0으로 되돌려 다음 글자를 새 단어로 센다.
.Lseparator:
    cmp rbx, r15
    cmovb rbx, r15
    xor r15d, r15d
# 버퍼가 끝나면 현재 줄 길이와 최장 줄 길이를 메모리에 보존해 다음 fread로 연결한다.
.Lnext:
    cmp rsi, rdi
    jb .Lscan
    mov [rip + current_line], r8
    mov [rip + longest_line], r9
    jmp .Lread

# 반환값 0은 EOF와 읽기 오류를 구분하지 못하므로 ferror를 별도로 확인한다.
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
    # 개행 없이 끝난 내용이 남아 있을 때만 레코드 수에 1을 더한다.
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
    # 출력 버퍼를 실제 스트림에 쓰고 마지막 쓰기 오류도 점검한다.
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

# 링커에 실행 가능한 스택이 필요하지 않음을 알려 주는 메타데이터다.
.section .note.GNU-stack,"",@progbits
