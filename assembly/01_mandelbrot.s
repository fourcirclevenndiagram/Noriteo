# 만델브로 집합을 문자로 그린다. julia 인수를 주면 줄리아 집합을 그린다.
# gcc assembly/01_mandelbrot.s -o demo
# ./demo 또는 ./demo julia
.intel_syntax noprefix
.equ WIDTH, 79
.equ HEIGHT, 33
.equ LIMIT, 96

.section .rodata
mandel_title:
    .asciz "Mandelbrot set"
julia_title:
    .asciz "Julia set  |  c = -0.8 + 0.156i"
option:
    .asciz "julia"
usage:
    .asciz "Usage: %s [julia]\n"
summary:
    .asciz "%u of %u pixels stayed bounded for %u iterations.\n"
shades:
    .ascii "   .,:;irsXA253hMHGS#9B&"
.equ DARKEST, . - shades - 1
.balign 8
step_x:
    .double 0.046875
step_y:
    .double 0.078125
julia_x:
    .double -0.8
julia_y:
    .double 0.156
radius_squared:
    .double 4.0

.section .bss
scanline:
    .skip WIDTH + 1

.text
.globl main
.type main, @function
main:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rsi
    xor r14d, r14d
    lea rax, mandel_title[rip]
    cmp edi, 1
    je .Lrender
    cmp edi, 2
    jne .Lusage
    mov rdi, [rbx + 8]
    lea rsi, option[rip]
    call strcmp@PLT
    test eax, eax
    jne .Lusage
    mov r14d, 1
    lea rax, julia_title[rip]
.Lrender:
    mov rdi, rax
    call puts@PLT
    lea rbx, scanline[rip]
    xor r15d, r15d
    xor r12d, r12d
.Lrow:
    xor r13d, r13d
.Lpixel:
    # 만델브로 집합은 원점을 오른쪽에 두고 줄리아 집합은 중앙에 둔다.
    mov eax, r13d
    sub eax, WIDTH / 2
    test r14d, r14d
    jnz .Lscale
    sub eax, 10
.Lscale:
    cvtsi2sd xmm0, eax
    mulsd xmm0, step_x[rip]
    mov eax, r12d
    sub eax, HEIGHT / 2
    cvtsi2sd xmm1, eax
    mulsd xmm1, step_y[rip]
    mov edi, r14d
    call escape_time
    cmp eax, LIMIT + 1
    je .Lbounded
    # 빠르게 벗어난 점은 밝게, 늦게 벗어난 점은 짙게 표시한다.
    mov edx, DARKEST
    cmp eax, edx
    cmova eax, edx
    lea rdx, shades[rip]
    mov al, [rdx + rax]
    jmp .Lplot
.Lbounded:
    inc r15d
    mov al, '@'
.Lplot:
    mov [rbx + r13], al
    inc r13d
    cmp r13d, WIDTH
    jb .Lpixel
    mov rdi, rbx
    call puts@PLT
    inc r12d
    cmp r12d, HEIGHT
    jb .Lrow
    lea rdi, summary[rip]
    mov esi, r15d
    mov edx, WIDTH * HEIGHT
    mov ecx, LIMIT
    xor eax, eax
    call printf@PLT
    xor eax, eax
    jmp .Ldone
.Lusage:
    mov rdx, [rbx]
    lea rsi, usage[rip]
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
.size main, . - main

# xmm0, xmm1에 픽셀 좌표를 받아 |z| > 2가 되는 첫 회차를 반환한다.
# 한도까지 남은 점은 LIMIT + 1로 구별한다.
.type escape_time, @function
escape_time:
    test edi, edi
    jnz .Ljulia
    movapd xmm2, xmm0
    movapd xmm3, xmm1
    pxor xmm0, xmm0
    pxor xmm1, xmm1
    jmp .Linit
.Ljulia:
    movsd xmm2, julia_x[rip]
    movsd xmm3, julia_y[rip]
.Linit:
    xor eax, eax
.Literate:
    # z = x + yi, z' = x*x - y*y + Re(c) + (2*x*y + Im(c))i
    movapd xmm4, xmm0
    movapd xmm5, xmm1
    mulsd xmm4, xmm0
    mulsd xmm5, xmm1
    movapd xmm6, xmm4
    addsd xmm6, xmm5
    comisd xmm6, radius_squared[rip]
    ja .Lreturn
    inc eax
    cmp eax, LIMIT
    ja .Lreturn
    mulsd xmm1, xmm0
    addsd xmm1, xmm1
    addsd xmm1, xmm3
    subsd xmm4, xmm5
    addsd xmm4, xmm2
    movapd xmm0, xmm4
    jmp .Literate
.Lreturn:
    ret
.size escape_time, . - escape_time
.section .note.GNU-stack,"",@progbits
