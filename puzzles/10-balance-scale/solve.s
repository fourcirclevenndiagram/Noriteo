# x86-64 GNU assembler, Intel syntax; linked against libc for output.
.intel_syntax noprefix
.section .rodata
weights: .long 2,5,9,14,23
fmt: .asciz "%d %d %d %d %d %d\n"
no_solution: .asciz "NO SOLUTION"
.section .data
best_count: .long 6
best_code: .long 0
.section .bss
.lcomm signs,20
.text
.globl main
main:
    push rbp
    mov rbp,rsp
    xor r8d,r8d                 # base-3 assignment index
.outer:
    mov eax,r8d
    xor r9d,r9d                 # index of weight
    xor r10d,r10d               # signed sum
    xor r11d,r11d               # nonzero weights
    lea rsi,weights[rip]
.inner:
    xor edx,edx
    mov ecx,3
    div ecx                      # eax = quotient, edx = ternary digit
    dec edx                      # digit - 1 gives -1, 0, 1
    test edx,edx
    jz .skip_count
    inc r11d
.skip_count:
    imul edx,[rsi+r9*4]
    add r10d,edx
    inc r9d
    cmp r9d,5
    jl .inner
    cmp r10d,29
    jne .next
    cmp r11d,best_count[rip]
    jge .next
    mov best_count[rip],r11d
    mov best_code[rip],r8d
.next:
    inc r8d
    cmp r8d,243
    jl .outer
    cmp dword ptr best_count[rip],6
    je .none
    mov eax,best_code[rip]
    xor r9d,r9d
    lea rsi,signs[rip]
.decode:
    xor edx,edx
    mov ecx,3
    div ecx
    dec edx
    mov [rsi+r9*4],edx
    inc r9d
    cmp r9d,5
    jl .decode
    lea rdi,fmt[rip]
    mov esi,best_count[rip]
    mov edx,signs[rip]
    mov ecx,signs+4[rip]
    mov r8d,signs+8[rip]
    mov r9d,signs+12[rip]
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
.done:
    xor eax,eax
    leave
    ret
.section .note.GNU-stack,"",@progbits
