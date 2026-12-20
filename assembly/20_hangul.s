# UTF-8 문자열에서 한글 완성형 음절을 골라 초성, 중성, 종성으로 나눈다.
# 빌드   gcc assembly/20_hangul.s -o demo
# 실행   ./demo "한글 놀이터!"     인수를 생략하면 예제 문장을 분석한다.
# 대상은 U+AC00~U+D7A3이다. 이 범위 밖의 문자와 잘못된 바이트는 건너뛴다.
.intel_syntax noprefix
.equ S_BASE, 0xAC00
.equ S_LAST, 0xD7A3
.equ MEDIAL_COUNT, 21
.equ FINAL_COUNT, 28

.section .rodata
sample:  .asciz "한글 놀이터"
usage:   .asciz "Usage: %s [UTF-8 text]\n"
heading: .asciz "글자    유니코드    초성    중성    종성"
row:     .asciz " %.3s      U+%04X      %.3s      %.3s      %.3s\n"
summary: .asciz "\n총 %u음절, 받침 있는 음절 %u개\n"

# 호환 자모는 UTF-8에서 한 글자가 3바이트다. 종성 0은 받침 없음이다.
initials: .ascii "ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ"
medials:  .ascii "ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ"
finals:   .ascii "－ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ"

.text
.globl main
.type main, @function
main:
    push rbx
    push r12
    push r13
    lea rbx, [rip + sample]
    cmp edi, 1
    je .Lstart
    cmp edi, 2
    jne .Lusage
    mov rbx, [rsi + 8]
.Lstart:
    lea rdi, [rip + heading]
    call puts@PLT
    xor r12d, r12d
    xor r13d, r13d
.Lscan:
    cmp byte ptr [rbx], 0
    je .Lsummary
    mov rdi, rbx
    call read_syllable
    test eax, eax
    jz .Lskip
    inc r12d
    mov r10d, eax
    sub eax, S_BASE

    # 음절 번호 = (초성 번호 * 21 + 중성 번호) * 28 + 종성 번호
    xor edx, edx
    mov ecx, FINAL_COUNT
    div ecx
    test edx, edx
    jz .Lno_final
    inc r13d
.Lno_final:
    lea r9, [rip + finals]
    lea edx, [rdx + rdx*2]
    add r9, rdx

    xor edx, edx
    mov ecx, MEDIAL_COUNT
    div ecx
    lea r8, [rip + medials]
    lea edx, [rdx + rdx*2]
    add r8, rdx
    lea rcx, [rip + initials]
    lea eax, [rax + rax*2]
    add rcx, rax

    mov edx, r10d
    mov rsi, rbx
    lea rdi, [rip + row]
    xor eax, eax
    call printf@PLT
    add rbx, 3
    jmp .Lscan
.Lskip:
    inc rbx
    jmp .Lscan
.Lsummary:
    lea rdi, [rip + summary]
    mov esi, r12d
    mov edx, r13d
    xor eax, eax
    call printf@PLT
    xor eax, eax
    jmp .Ldone
.Lusage:
    mov rdx, [rsi]
    lea rsi, [rip + usage]
    mov edi, 2
    xor eax, eax
    call dprintf@PLT
    mov eax, 2
.Ldone:
    pop r13
    pop r12
    pop rbx
    ret
.size main, .-main

# rdi가 가리키는 3바이트가 현대 한글 음절이면 코드 포인트, 아니면 0을 준다.
# 앞 바이트가 범위에 들어올 때만 다음 바이트를 읽어 문자열 끝을 넘지 않는다.
.type read_syllable, @function
read_syllable:
    movzx eax, byte ptr [rdi]
    cmp eax, 0xEA
    jb .Lother
    cmp eax, 0xED
    ja .Lother
    and eax, 15
    movzx edx, byte ptr [rdi + 1]
    sub edx, 0x80
    cmp edx, 63
    ja .Lother
    shl eax, 6
    or eax, edx
    movzx edx, byte ptr [rdi + 2]
    sub edx, 0x80
    cmp edx, 63
    ja .Lother
    shl eax, 6
    or eax, edx
    cmp eax, S_BASE
    jb .Lother
    cmp eax, S_LAST
    ja .Lother
    ret
.Lother:
    xor eax, eax
    ret
.size read_syllable, .-read_syllable
.section .note.GNU-stack,"",@progbits
