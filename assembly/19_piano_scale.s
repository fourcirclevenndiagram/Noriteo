# 12평균율의 장음계와 자연단음계를 만든다. A4는 MIDI 69번, 440Hz이다.
# 빌드   gcc assembly/19_piano_scale.s -o demo
# 실행   ./demo 60 major   또는   ./demo 57 minor
# 첫 인수는 시작 MIDI 번호(0~115), 둘째 인수는 major 또는 minor이다.
# 기본값은 C4 장음계다. 검은 건반의 음이름은 모두 샤프로 표기한다.
.intel_syntax noprefix

.section .rodata
major:   .asciz "major"
minor:   .asciz "minor"
usage:   .asciz "Usage: %s [root_midi_0_to_115 [major|minor]]\n"
title:   .asciz "Piano scale  |  %s  |  A4 = 440 Hz\n"
heading: .asciz "Degree   Note    MIDI    Frequency"
row:     .asciz "%4d     %2s%-2d    %3d     %9.3f Hz\n"

# 각 음을 으뜸음에서 몇 반음 올려야 하는지 기록한다.
major_steps: .byte 0, 2, 4, 5, 7, 9, 11, 12
minor_steps: .byte 0, 2, 3, 5, 7, 8, 10, 12
notes:
    .ascii "C\0\0C#\0D\0\0D#\0E\0\0F\0\0"
    .ascii "F#\0G\0\0G#\0A\0\0A#\0B\0\0"
.balign 8
a4_hz:   .double 440.0
ratio:   .double 1.0594630943592953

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
    mov r13d, 60
    lea r14, [rip + major_steps]
    lea r15, [rip + major]
    cmp edi, 1
    je .Lstart
    cmp edi, 3
    ja .Lusage
    mov rdx, [r12 + 8]
    cmp byte ptr [rdx], 0
    je .Lusage
    xor r13d, r13d
.Lparse:
    movzx eax, byte ptr [rdx]
    sub eax, '0'
    cmp eax, 9
    ja .Lusage
    imul r13d, r13d, 10
    add r13d, eax
    cmp r13d, 115
    ja .Lusage
    inc rdx
    cmp byte ptr [rdx], 0
    jne .Lparse
    cmp edi, 2
    je .Lstart
    mov rdi, [r12 + 16]
    mov rsi, r15
    call strcmp@PLT
    test eax, eax
    jz .Lstart
    mov rdi, [r12 + 16]
    lea r15, [rip + minor]
    mov rsi, r15
    call strcmp@PLT
    test eax, eax
    jnz .Lusage
    lea r14, [rip + minor_steps]
.Lstart:
    lea rdi, [rip + title]
    mov rsi, r15
    xor eax, eax
    call printf@PLT
    lea rdi, [rip + heading]
    call puts@PLT
    xor ebx, ebx
.Ldegree:
    movzx r12d, byte ptr [r14 + rbx]
    add r12d, r13d
    mov edi, r12d
    call frequency

    # MIDI 번호를 12로 나눈 몫에서 1을 빼면 옥타브, 나머지는 음이름이다.
    mov eax, r12d
    xor edx, edx
    mov ecx, 12
    div ecx
    lea ecx, [rax - 1]
    lea edx, [rdx + rdx*2]
    lea rax, [rip + notes]
    add rdx, rax
    mov r8d, r12d
    lea esi, [rbx + 1]
    lea rdi, [rip + row]
    mov eax, 1                     # 가변 인수로 전달할 XMM 레지스터 1개
    call printf@PLT
    inc ebx
    cmp ebx, 8
    jb .Ldegree
    xor eax, eax
    jmp .Ldone
.Lusage:
    mov rdx, [r12]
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

# 입력 edi = MIDI 번호, 반환 xmm0 = 440 * 2^((번호 - 69) / 12)
# 건반 한 칸마다 2의 12제곱근을 곱하거나 나눠 표준 수학 라이브러리 없이 계산한다.
.type frequency, @function
frequency:
    movsd xmm0, [rip + a4_hz]
    movsd xmm1, [rip + ratio]
    sub edi, 69
    jz .Lreturn
    jl .Ldown
.Lup:
    mulsd xmm0, xmm1
    dec edi
    jnz .Lup
    ret
.Ldown:
    divsd xmm0, xmm1
    inc edi
    jnz .Ldown
.Lreturn:
    ret
.size frequency, .-frequency
.section .note.GNU-stack,"",@progbits
