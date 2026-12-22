# 열과 대각선을 비트로 표시해 N개의 퀸 배치를 모두 세고 첫 번째 해를 그린다.
# 빌드와 실행  gcc assembly/08_n_queens.s -o demo && ./demo
# 크기 지정  ./demo 10  (기본 8, 허용 범위 1~14)
# 읽는 법: GNU as의 Intel 문법으로, 보통 "명령어 목적지, 원본" 순서다.
# x86-64 Linux의 System V ABI: 정수/포인터 인수는 rdi, rsi, rdx, rcx, r8, r9 순서다.
# 일반 정수 반환값은 rax(eax), 실수 반환값은 xmm0에 놓인다.
# rbx와 r12~r15는 호출받은 함수가 보존해야 하며, 호출 전에 rsp는 16바이트 정렬을 맞춘다.
# rip 상대 주소 지정은 현재 명령어 위치를 기준으로 데이터의 주소를 구해 위치 독립 코드를 만든다.
# .L로 시작하는 레이블은 어셈블러 내부 분기 표지다. cmp/test 이후 jcc가 플래그를 읽어 분기한다.
# call printf@PLT처럼 외부 함수는 PLT를 통해 호출하며, 가변 인수 호출 전 AL에는 사용한 XMM 레지스터 수를 둔다.
.intel_syntax noprefix
.equ MAX_N, 14

# 읽기 전용 데이터: 출력 형식, 테이블, 상수 등을 저장한다. .asciz는 끝에 NUL을 붙인다.
.section .rodata
usage:      .asciz "Usage: %s [board size 1..14]\n"
summary:    .asciz "%d-QUEENS  /  solutions = %lu\n"
intro:      .asciz "First solution (Q = queen)"
empty:      .asciz "No placement is possible."

# 초기값이 0인 저장 공간. .skip으로 필요한 바이트 수만 예약한다.
.section .bss
.balign 8
total:      .skip 8
full_mask:  .skip 4
first:      .skip MAX_N
line:       .skip 2 * MAX_N

# 이제 실제로 CPU가 실행할 명령어 영역이다.
.section .text
# edi는 행 번호, esi는 점유한 열, edx와 ecx는 두 방향의 대각선 공격 범위다.
# 재귀 호출이 끝날 때 다음 후보를 고를 수 있도록 각 행의 상태를 보존한다.
.type search, @function
# full_mask까지 모든 열을 채웠을 때 퀸 N개를 배치한 하나의 해가 완성된다.
search:
    cmp esi, DWORD PTR [rip + full_mask]
    je .Lsolution
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov r12d, edi
    mov r13d, esi
    mov r14d, edx
    mov r15d, ecx
    # 현재 열/두 대각선의 공격 비트를 OR하고 NOT하면 빈 후보 열을 얻는다. 보드 밖 비트는 마스크로 제거한다.
    mov ebx, esi
    or ebx, edx
    or ebx, ecx
    not ebx
    and ebx, DWORD PTR [rip + full_mask]
# 현재 행의 후보 비트를 하나씩 꺼내 재귀적으로 다음 행을 탐색한다.
.Lcandidate:
    test ebx, ebx
    jz .Lbacktrack
    mov eax, ebx
    # 2의 보수 성질 x & (-x)로 가장 낮은 1비트만 추출한다.
    neg eax
    and eax, ebx
    xor ebx, eax

# 첫 해가 완성될 때까지는 선택한 열을 행별로 덮어쓴다.
    cmp QWORD PTR [rip + total], 0
    jne .Ldescend
    # bit scan forward는 가장 낮은 1비트의 번호를 얻는다. 첫 해를 그릴 때 열 번호가 된다.
    bsf r9d, eax
    lea r8, [rip + first]
    mov BYTE PTR [r8 + r12], r9b
# 다음 행에서의 대각선 공격 범위는 각각 왼쪽/오른쪽으로 한 비트 이동한다.
.Ldescend:
    lea edi, [r12 + 1]
    mov esi, r13d
    or esi, eax
    mov edx, r14d
    or edx, eax
    shl edx, 1
    mov ecx, r15d
    or ecx, eax
    shr ecx, 1
    call search
    jmp .Lcandidate
# 후보를 모두 탐색했으면 지역 상태를 복원하고 이전 행의 호출 위치로 돌아간다.
.Lbacktrack:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
.Lsolution:
    inc QWORD PTR [rip + total]
    ret
.size search, .-search

# main 심볼을 외부에 공개하여 C 런타임이 이 함수를 호출할 수 있게 한다.
.globl main
.type main, @function
# r12d에 보드 크기 n을 보존하고 명령행 인수를 검증한 뒤 탐색과 출력까지 맡는다.
main:
    push rbx
    push r12
    push r13
    mov r12d, 8
    cmp edi, 1
    je .Lsolve
    cmp edi, 2
    jne .Lusage
    mov rdx, QWORD PTR [rsi + 8]
    xor r12d, r12d
# 문자열을 수로 누적하면서 MAX_N보다 크면 즉시 종료한다.
.Lparse:
    movzx eax, BYTE PTR [rdx]
    test eax, eax
    jz .Lvalidate
    sub eax, '0'
    cmp eax, 9
    ja .Lusage
    imul r12d, r12d, 10
    add r12d, eax
    cmp r12d, MAX_N
    ja .Lusage
    inc rdx
    jmp .Lparse
.Lvalidate:
    test r12d, r12d
    jz .Lusage

# (1 << n)-1을 만들어 n개의 사용 가능한 열만 1로 표시한다. 모든 공격 비트가 비어 있는 상태에서 시작한다.
.Lsolve:
    mov ecx, r12d
    mov eax, 1
    shl eax, cl
    dec eax
    mov DWORD PTR [rip + full_mask], eax
    xor edi, edi
    xor esi, esi
    xor edx, edx
    xor ecx, ecx
    call search
    lea rdi, [rip + summary]
    mov esi, r12d
    mov rdx, QWORD PTR [rip + total]
    xor eax, eax
    call printf@PLT
    cmp QWORD PTR [rip + total], 0
    je .Lempty
    lea rdi, [rip + intro]
    call puts@PLT
    lea r13, [rip + first]
    xor ebx, ebx

# 한 행을 ". . . " 형태로 채운 다음 퀸을 표시하고 마지막 공백을 지운다.
# 하나의 행을 2바이트씩 채운다. 0x202e는 리틀엔디언에서 점과 공백을 만든다.
.Lrow:
    lea rdi, [rip + line]
    mov ecx, r12d
    mov eax, 0x202e
    rep stosw
    mov BYTE PTR [rdi - 1], 0
    lea rdi, [rip + line]
    movzx eax, BYTE PTR [r13 + rbx]
    # 첫 해의 열 번호를 2배로 곱해 해당 위치에 퀸을 표시한다.
    mov BYTE PTR [rdi + 2*rax], 'Q'
    call puts@PLT
    inc ebx
    cmp ebx, r12d
    jb .Lrow
    jmp .Lok
.Lempty:
    lea rdi, [rip + empty]
    call puts@PLT
.Lok:
    xor eax, eax
    jmp .Ldone
.Lusage:
    mov rdx, QWORD PTR [rsi]
    lea rsi, [rip + usage]
    mov rdi, QWORD PTR [rip + stderr@GOTPCREL]
    mov rdi, QWORD PTR [rdi]
    xor eax, eax
    call fprintf@PLT
    mov eax, 2
.Ldone:
    pop r13
    pop r12
    pop rbx
    ret
.size main, .-main
# 링커에 실행 가능한 스택이 필요하지 않음을 알려 주는 메타데이터다.
.section .note.GNU-stack,"",@progbits
