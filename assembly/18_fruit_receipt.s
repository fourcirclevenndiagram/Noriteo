# 과일 가게 영수증 예제. 가격은 가상이며 같은 품목 3개마다 1개가 반값이다.
# 빌드   gcc assembly/18_fruit_receipt.s -o demo
# 실행   ./demo 2 3 0 4   사과, 배, 오렌지, 키위 수량을 0~999 사이로 입력한다.
# 인수가 없으면 위의 장바구니를 사용한다. 계산은 모두 원 단위 정수로 한다.
# 읽는 법: GNU as의 Intel 문법으로, 보통 "명령어 목적지, 원본" 순서다.
# x86-64 Linux의 System V ABI: 정수/포인터 인수는 rdi, rsi, rdx, rcx, r8, r9 순서다.
# 일반 정수 반환값은 rax(eax), 실수 반환값은 xmm0에 놓인다.
# rbx와 r12~r15는 호출받은 함수가 보존해야 하며, 호출 전에 rsp는 16바이트 정렬을 맞춘다.
# rip 상대 주소 지정은 현재 명령어 위치를 기준으로 데이터의 주소를 구해 위치 독립 코드를 만든다.
# .L로 시작하는 레이블은 어셈블러 내부 분기 표지다. cmp/test 이후 jcc가 플래그를 읽어 분기한다.
# call printf@PLT처럼 외부 함수는 PLT를 통해 호출하며, 가변 인수 호출 전 AL에는 사용한 XMM 레지스터 수를 둔다.
.intel_syntax noprefix
.equ ITEMS, 4
.equ MAX_QTY, 999

# 읽기 전용 데이터: 출력 형식, 테이블, 상수 등을 저장한다. .asciz는 끝에 NUL을 붙인다.
.section .rodata
title:  .asciz "FRUIT STAND     |     Every third item of a kind is half price"
rule:   .asciz "--------------------------------------------------------------"
head:   .asciz "Item          Unit (KRW)    Qty       Discount         Amount"
row:    .asciz "%-10s    %10u   %4u     %10u     %10u\n"
summary:.asciz "Units: %u\nSubtotal: %u KRW\nSaved:    %u KRW\nTotal:    %u KRW\n"
usage:  .asciz "Usage: %s [apples pears oranges kiwis]   (0..%u each)\n"
# 각 이름은 NUL 문자를 포함해 8바이트이다.
names:  .ascii "Apple\0\0\0"
        .ascii "Pear\0\0\0\0"
        .ascii "Orange\0\0"
        .ascii "Kiwi\0\0\0\0"
.balign 4
prices: .long 1500, 2500, 1200, 800

# 초기값이 있는 수정 가능한 데이터 영역이다.
.section .data
quantities: .long 2, 3, 0, 4

# 이제 실제로 CPU가 실행할 명령어 영역이다.
.text
# main 심볼을 외부에 공개하여 C 런타임이 이 함수를 호출할 수 있게 한다.
.globl main
.type main, @function
# r12는 처음 argv 주소, 이후 총 수량; r13은 수량 배열, ebx는 품목 번호, r14d/r15d는 할인 전 금액/할인액 누계다.
main:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov r12, rsi
    lea r13, [rip + quantities]
    cmp edi, 1
    je .Lprint
    cmp edi, ITEMS + 1
    jne .Lusage

    # 모든 인수가 유효할 때만 영수증 출력을 시작한다.
    xor ebx, ebx
# argv[1]부터 ITEMS개의 문자열을 하나씩 숫자로 바꿔 수량 배열에 넣는다.
.Lparse:
    mov rdi, [r12 + rbx*8 + 8]
    call parse_quantity
    test eax, eax
    js .Lusage
    mov [r13 + rbx*4], eax
    inc ebx
    cmp ebx, ITEMS
    jb .Lparse
# 모든 인수에 대한 검증을 완료했으므로 제목과 표의 헤더부터 출력한다.
.Lprint:
    lea rdi, [rip + title]
    call puts@PLT
    lea rdi, [rip + rule]
    call puts@PLT
    lea rdi, [rip + head]
    call puts@PLT
    xor ebx, ebx
    xor r12d, r12d                   # 총 수량
    xor r14d, r14d                   # 할인 전 상품 금액
    xor r15d, r15d                   # 총 할인액
# 수량이 0인 품목은 영수증에서 생략한다. 그 외에는 할인 및 금액을 계산한다.
.Litem:
    mov ecx, [r13 + rbx*4]
    test ecx, ecx
    jz .Lnext
    add r12d, ecx

    # 할인액 = floor(수량 / 3) * (단가 / 2). 모든 단가는 짝수다.
    mov eax, ecx
    xor edx, edx
    mov edi, 3
    # edx:eax를 3으로 나누어 완전한 세 묶음의 개수를 eax에서 얻는다. 나머지 개는 할인되지 않는다.
    div edi
    lea rsi, [rip + prices]
    mov edx, [rsi + rbx*4]
    mov r8d, edx
    # 짝수 단가를 2로 나눠 반값 할인을 계산한다. 실수를 사용하지 않는다.
    shr r8d, 1
    imul r8d, eax
    add r15d, r8d

    # 단가*수량으로 할인 전 금액을 구한 다음 할인액을 빼 결제액을 얻는다.
    mov r9d, edx
    imul r9d, ecx
    add r14d, r9d
    sub r9d, r8d
    lea rsi, [rip + names]
    # 품목 이름을 8바이트 고정 길이로 배치했으므로 번호*8로 문자열 주소를 찾는다.
    lea rsi, [rsi + rbx*8]
    lea rdi, [rip + row]
    xor eax, eax
    call printf@PLT
.Lnext:
    inc ebx
    cmp ebx, ITEMS
    jb .Litem

    lea rdi, [rip + rule]
    call puts@PLT
    lea rdi, [rip + summary]
    mov esi, r12d
    mov edx, r14d
    mov ecx, r15d
    mov r8d, r14d
    # 전체 결제액 = 할인 전 합계 - 모든 품목 할인액. 이 값은 printf 마지막 정수 인수다.
    sub r8d, r15d
    xor eax, eax
    call printf@PLT
    xor eax, eax
    jmp .Ldone
.Lusage:
    mov rdx, [r12]
    mov ecx, MAX_QTY
    lea rsi, [rip + usage]
    mov edi, 2
    xor eax, eax
    call dprintf@PLT
    mov eax, 2
.Ldone:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
.size main, .-main

# 부호와 공백은 받지 않는다. 매 자릿수마다 범위를 검사해 오버플로를 막는다.
.type parse_quantity, @function
# 빈 문자열과 숫자 이외 문자는 -1 오류를 반환하며 0은 유효한 수량이다.
parse_quantity:
    xor eax, eax
    cmp byte ptr [rdi], 0
    je .Linvalid
.Ldigit:
    movzx edx, byte ptr [rdi]
    sub edx, '0'
    cmp edx, 9
    ja .Linvalid
    imul eax, eax, 10
    add eax, edx
    cmp eax, MAX_QTY
    ja .Linvalid
    inc rdi
    cmp byte ptr [rdi], 0
    jne .Ldigit
    ret
.Linvalid:
    mov eax, -1
    ret
.size parse_quantity, .-parse_quantity
# 링커에 실행 가능한 스택이 필요하지 않음을 알려 주는 메타데이터다.
.section .note.GNU-stack,"",@progbits
