# 홀수만 저장하는 에라토스테네스의 체로 상한 이하의 소수를 구한다.
# 빌드  gcc assembly/15_prime_sieve.s -o demo
# 실행  ./demo [상한]   2~1000000 사이의 10진수, 기본값 100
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
title:
    .asciz "Primes through %u\n"
cell:
    .asciz "%7u"
total:
    .asciz "Count = %u\n"
usage:
    .asciz "Usage: %s [LIMIT]  (decimal digits, 2..1000000)\n"
memory_error:
    .asciz "calloc"

# 이제 실제로 CPU가 실행할 명령어 영역이다.
.text
# main 심볼을 외부에 공개하여 C 런타임이 이 함수를 호출할 수 있게 한다.
.globl main
.type main, @function
# r12d=상한, r13=합성수 표시 배열 주소, ebx=출력 후보, r14d=소수 개수, r15d=현재 행에 출력한 수다.
main:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov r12d, 100
    cmp edi, 1
    je .Lallocate
    cmp edi, 2
    jne .Lusage
    mov rdi, [rsi + 8]
    xor r12d, r12d
# 입력값을 한 자리씩 계산하고 백만 이하인지 즉시 확인해 곱셈 범위를 제한한다.
.Lparse:
    movzx eax, byte ptr [rdi]
    test eax, eax
    jz .Lcheck_limit
    sub eax, '0'
    cmp eax, 9
    ja .Lusage
    imul r12d, r12d, 10
    add r12d, eax
    cmp r12d, 1000000
    ja .Lusage
    inc rdi
    jmp .Lparse
.Lcheck_limit:
    cmp r12d, 2
    jb .Lusage

# 홀수만 저장하면 상한 범위의 약 절반 길이만 필요하다. calloc은 할당과 동시에 0으로 초기화한다.
.Lallocate:
    # i번째 바이트는 2i+1의 합성수 여부를 나타낸다. 1은 검사에서 제외한다.
    lea edi, [r12 + 1]
    shr edi, 1
    mov esi, 1
    call calloc@PLT
    # calloc의 NULL 반환은 메모리 할당 실패다.
    test rax, rax
    jz .Lfailure
    mov r13, rax
    mov rdi, rax
    mov esi, r12d
    # 아직 표시가 없는 홀수를 소수 후보로 보고 그 홀수 배수를 합성수로 기록한다.
    call mark_composites

    lea rdi, [rip + title]
    mov esi, r12d
    xor eax, eax
    call printf@PLT
    # 유일한 짝수 소수인 2부터 출력한다. 나머지는 홀수만 순회한다.
    mov ebx, 2
    xor r14d, r14d
    xor r15d, r15d
# 소수를 하나 출력하며 현재 행과 전체 개수를 증가시킨다.
.Lprint:
    lea rdi, [rip + cell]
    mov esi, ebx
    xor eax, eax
    call printf@PLT
    inc r14d
    inc r15d
    cmp r15d, 10
    jne .Ladvance
    mov edi, 10
    call putchar@PLT
    xor r15d, r15d
.Ladvance:
    # 2에서 3으로, 그 뒤에는 2씩 전진한다.
    inc ebx
    or ebx, 1
    cmp ebx, r12d
    ja .Lsummary
    mov eax, ebx
    # 홀수 x의 배열 인덱스는 (x-1)/2이고, 정수 우측 시프트 결과와 같다.
    shr eax, 1
    cmp byte ptr [r13 + rax], 0
    jne .Ladvance
    jmp .Lprint

# 마지막 행을 마무리하고 전체 개수를 출력한 뒤 free로 할당 메모리를 반환한다.
.Lsummary:
    test r15d, r15d
    jz .Lcount
    mov edi, 10
    call putchar@PLT
.Lcount:
    lea rdi, [rip + total]
    mov esi, r14d
    xor eax, eax
    call printf@PLT
    mov rdi, r13
    call free@PLT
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
    jmp .Ldone
.Lfailure:
    lea rdi, [rip + memory_error]
    call perror@PLT
    mov eax, 1
.Ldone:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
.size main, .-main

# rdi에 체의 시작 주소, esi에 상한을 받는다.
# p보다 작은 인수를 갖는 배수는 이미 표시되었으므로 p의 제곱에서 시작한다.
.type mark_composites, @function
# ecx가 홀수 소수 후보 p, eax가 p²에서 시작하는 배수다.
mark_composites:
    mov ecx, 3
# p²가 상한을 초과하면 더 지울 합성수는 없다. 현재 후보가 이미 합성수이면 건너뛴다.
.Lfactor:
    mov eax, ecx
    imul eax, ecx
    cmp eax, esi
    ja .Lmarked
    mov edx, ecx
    shr edx, 1
    cmp byte ptr [rdi + rdx], 0
    jne .Lnext_factor
# 배수에 대응하는 배열 칸을 1로 표시하고 다음 홀수 배수로 이동한다.
.Lmark:
    mov edx, eax
    shr edx, 1
    mov byte ptr [rdi + rdx], 1
    lea eax, [rax + rcx*2]          # 다음 홀수 배수는 2p만큼 떨어져 있다.
    cmp eax, esi
    jbe .Lmark
.Lnext_factor:
    add ecx, 2
    jmp .Lfactor
.Lmarked:
    ret
.size mark_composites, .-mark_composites

# 링커에 실행 가능한 스택이 필요하지 않음을 알려 주는 메타데이터다.
.section .note.GNU-stack,"",@progbits
