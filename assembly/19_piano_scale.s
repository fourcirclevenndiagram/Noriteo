# 12평균율의 장음계와 자연단음계를 만든다. A4는 MIDI 69번, 440Hz이다.
# 빌드   gcc assembly/19_piano_scale.s -o demo
# 실행   ./demo 60 major   또는   ./demo 57 minor
# 첫 인수는 시작 MIDI 번호(0~115), 둘째 인수는 major 또는 minor이다.
# 기본값은 C4 장음계다. 검은 건반의 음이름은 모두 샤프로 표기한다.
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

# 이제 실제로 CPU가 실행할 명령어 영역이다.
.text
# main 심볼을 외부에 공개하여 C 런타임이 이 함수를 호출할 수 있게 한다.
.globl main
.type main, @function
# r12=argv 또는 계산 중 MIDI 번호, r13d=시작 MIDI, r14=음정 배열, r15=음계 이름 주소다.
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
# MIDI 시작 번호를 직접 파싱하고 115를 넘지 않게 하여 한 옥타브 이후에도 MIDI 127 이하를 유지한다.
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
    # 0이 반환되면 선택 음계 이름과 입력 문자열이 일치한다. major/minor 외에는 사용법을 표시한다.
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
# 사용자가 선택한 음계의 제목과 표 머리글을 출력하고 8개 음을 순서대로 계산한다.
.Lstart:
    lea rdi, [rip + title]
    mov rsi, r15
    xor eax, eax
    call printf@PLT
    lea rdi, [rip + heading]
    call puts@PLT
    xor ebx, ebx
# 배열의 반음 오프셋을 루트 MIDI 번호에 더해 현재 도수의 MIDI 번호를 구한다.
.Ldegree:
    movzx r12d, byte ptr [r14 + rbx]
    add r12d, r13d
    mov edi, r12d
    # 정수 MIDI 번호를 edi에 전달하고 실수 주파수를 xmm0에 받아 둔다.
    call frequency

    # MIDI 번호를 12로 나눈 몫에서 1을 빼면 옥타브, 나머지는 음이름이다.
    mov eax, r12d
    xor edx, edx
    mov ecx, 12
    div ecx
    lea ecx, [rax - 1]
    # 3바이트 고정 길이 음이름 테이블의 주소를 찾는다. rdx의 3배를 계산한다.
    lea edx, [rdx + rdx*2]
    lea rax, [rip + notes]
    add rdx, rax
    mov r8d, r12d
    lea esi, [rbx + 1]
    lea rdi, [rip + row]
    # printf의 %f에는 xmm0의 double 값이 들어간다. System V ABI에서 AL은 XMM 레지스터 사용 수다.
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
# A4 기준으로 MIDI 번호 차이만큼 반음 비율을 반복해서 곱하거나 나눈다.
frequency:
    movsd xmm0, [rip + a4_hz]
    movsd xmm1, [rip + ratio]
    sub edi, 69
    jz .Lreturn
    jl .Ldown
# A4보다 높은 음은 반음당 약 1.059463배씩 증가시킨다.
.Lup:
    mulsd xmm0, xmm1
    dec edi
    jnz .Lup
    ret
# A4보다 낮은 음은 동일한 비율로 나눈다. edi가 0이 되면 계산이 끝난다.
.Ldown:
    divsd xmm0, xmm1
    inc edi
    jnz .Ldown
.Lreturn:
    ret
.size frequency, .-frequency
# 링커에 실행 가능한 스택이 필요하지 않음을 알려 주는 메타데이터다.
.section .note.GNU-stack,"",@progbits
