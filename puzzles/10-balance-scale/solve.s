# x86-64 GNU assembler, Intel syntax; linked against libc for output.
# 양팔 저울: 추 5개에 -1,0,+1 부호를 배정해 순합 29를 만드는 최소 사용 배치를 완전 탐색한다.
.intel_syntax noprefix
# .rodata에는 읽기 전용 무게 배열(.long은 4바이트), printf 포맷 문자열(.asciz는 NUL로 끝남)을 둔다.
.section .rodata
weights: .long 2,5,9,14,23
fmt: .asciz "%d %d %d %d %d %d\n"
no_solution: .asciz "NO SOLUTION"
# 초기값이 필요한 최적 개수/3진수 코드는 .data, 초기값 0인 부호 배열은 .bss에 둔다.
.section .data
best_count: .long 6
best_code: .long 0
.section .bss
.lcomm signs,20
.text
.globl main
# SysV x86-64 ABI에서 main은 일반 함수이며 rbp를 보존하고 스택 프레임을 구성한다.
main:
    push rbp
    mov rbp,rsp
    xor r8d,r8d                 # base-3 assignment index
# r8d는 바깥쪽 반복의 0~242 인덱스다. r9d는 추 번호, r10d는 무게 차이, r11d는 사용 개수이다.
.outer:
    mov eax,r8d
    xor r9d,r9d                 # index of weight
    xor r10d,r10d               # signed sum
    xor r11d,r11d               # nonzero weights
    lea rsi,weights[rip]
# div ecx는 EDX:EAX를 3으로 나눈 몫을 EAX에, 나머지를 EDX에 저장한다. EDX를 먼저 0으로 해야 한다.
.inner:
    xor edx,edx
    mov ecx,3
    div ecx                      # eax = quotient, edx = ternary digit
    dec edx                      # digit - 1 gives -1, 0, 1
    # 부호가 0이면 ZF가 설정되어 미사용 추의 개수는 증가시키지 않는다.
    test edx,edx
    jz .skip_count
    inc r11d
# rsi+r9*4는 4바이트 정수 배열의 주소 지정이다. imul로 부호와 추 무게를 곱해 r10d에 누적한다.
.skip_count:
    imul edx,[rsi+r9*4]
    add r10d,edx
    inc r9d
    cmp r9d,5
    jl .inner
    # 다섯 추를 처리한 후 필요 차이 29이고 현재 최솟값보다 추 개수가 적을 때만 기록한다.
    cmp r10d,29
    jne .next
    cmp r11d,best_count[rip]
    jge .next
    mov best_count[rip],r11d
    mov best_code[rip],r8d
# 3^5=243가지 할당 코드를 모두 검사할 때까지 바깥쪽 루프를 반복한다.
.next:
    inc r8d
    cmp r8d,243
    jl .outer
    cmp dword ptr best_count[rip],6
    je .none
    # 최적 코드를 다시 3진수로 분해하여 각 추의 방향을 signs 배열에 저장한다.
    mov eax,best_code[rip]
    xor r9d,r9d
    lea rsi,signs[rip]
# 앞에서처럼 DIV의 나머지에서 1을 빼며 짧은 반복으로 5개 부호를 순서대로 복원한다.
.decode:
    xor edx,edx
    mov ecx,3
    div ecx
    dec edx
    mov [rsi+r9*4],edx
    inc r9d
    cmp r9d,5
    jl .decode
    # printf 호출의 정수 및 포인터 인자 순서는 RDI, RSI, RDX, RCX, R8, R9이고 그 다음은 스택이다.
    lea rdi,fmt[rip]
    mov esi,best_count[rip]
    mov edx,signs[rip]
    mov ecx,signs+4[rip]
    mov r8d,signs+8[rip]
    mov r9d,signs+12[rip]
    # 마지막 추 부호를 스택으로 전달하면서 16바이트 호출 정렬을 유지한다. 가변 인수 함수에는 EAX=0으로 벡터 인자 없음도 알린다.
    sub rsp,16                   # sixth integer argument and ABI alignment
    mov eax,signs+16[rip]
    mov [rsp],eax
    xor eax,eax
    call printf@PLT
    add rsp,16
    jmp .done
.none:
    lea rdi,no_solution[rip]
    call puts@PLT
# 반환값 EAX=0을 설정하고 leave/ret으로 저장한 프레임과 호출자 흐름을 복원한다.
.done:
    xor eax,eax
    leave
    ret
.section .note.GNU-stack,"",@progbits
