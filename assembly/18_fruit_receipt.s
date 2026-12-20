# 과일 가게 영수증 예제. 가격은 가상이며 같은 품목 3개마다 1개가 반값이다.
# 빌드   gcc assembly/18_fruit_receipt.s -o demo
# 실행   ./demo 2 3 0 4   사과, 배, 오렌지, 키위 수량을 0~999 사이로 입력한다.
# 인수가 없으면 위의 장바구니를 사용한다. 계산은 모두 원 단위 정수로 한다.
.intel_syntax noprefix
.equ ITEMS, 4
.equ MAX_QTY, 999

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

.section .data
quantities: .long 2, 3, 0, 4

.text
.globl main
.type main, @function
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
.Lparse:
    mov rdi, [r12 + rbx*8 + 8]
    call parse_quantity
    test eax, eax
    js .Lusage
    mov [r13 + rbx*4], eax
    inc ebx
    cmp ebx, ITEMS
    jb .Lparse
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
.Litem:
    mov ecx, [r13 + rbx*4]
    test ecx, ecx
    jz .Lnext
    add r12d, ecx

    # 할인액 = floor(수량 / 3) * (단가 / 2). 모든 단가는 짝수다.
    mov eax, ecx
    xor edx, edx
    mov edi, 3
    div edi
    lea rsi, [rip + prices]
    mov edx, [rsi + rbx*4]
    mov r8d, edx
    shr r8d, 1
    imul r8d, eax
    add r15d, r8d

    mov r9d, edx
    imul r9d, ecx
    add r14d, r9d
    sub r9d, r8d
    lea rsi, [rip + names]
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
.section .note.GNU-stack,"",@progbits
