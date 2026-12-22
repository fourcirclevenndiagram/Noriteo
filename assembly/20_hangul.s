# UTF-8 문자열에서 한글 완성형 음절을 골라 초성, 중성, 종성으로 나눈다.
# 빌드   gcc assembly/20_hangul.s -o demo
# 실행   ./demo "한글 놀이터!"     인수를 생략하면 예제 문장을 분석한다.
# 대상은 U+AC00~U+D7A3이다. 이 범위 밖의 문자와 잘못된 바이트는 건너뛴다.
# 읽는 법: GNU as의 Intel 문법으로, 보통 "명령어 목적지, 원본" 순서다.
# x86-64 Linux의 System V ABI: 정수/포인터 인수는 rdi, rsi, rdx, rcx, r8, r9 순서다.
# 일반 정수 반환값은 rax(eax), 실수 반환값은 xmm0에 놓인다.
# rbx와 r12~r15는 호출받은 함수가 보존해야 하며, 호출 전에 rsp는 16바이트 정렬을 맞춘다.
# rip 상대 주소 지정은 현재 명령어 위치를 기준으로 데이터의 주소를 구해 위치 독립 코드를 만든다.
# .L로 시작하는 레이블은 어셈블러 내부 분기 표지다. cmp/test 이후 jcc가 플래그를 읽어 분기한다.
# call printf@PLT처럼 외부 함수는 PLT를 통해 호출하며, 가변 인수 호출 전 AL에는 사용한 XMM 레지스터 수를 둔다.
.intel_syntax noprefix
.equ S_BASE, 0xAC00
.equ S_LAST, 0xD7A3
.equ MEDIAL_COUNT, 21
.equ FINAL_COUNT, 28

# 읽기 전용 데이터: 출력 형식, 테이블, 상수 등을 저장한다. .asciz는 끝에 NUL을 붙인다.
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

# 이제 실제로 CPU가 실행할 명령어 영역이다.
.text
# main 심볼을 외부에 공개하여 C 런타임이 이 함수를 호출할 수 있게 한다.
.globl main
.type main, @function
# rbx는 입력 문자열의 현재 주소, r12d는 음절 수, r13d는 받침 있는 음절 수다.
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
# NUL을 만날 때까지 다음 한글 완성형 음절을 검사한다. 숫자가 0이면 분석 불가다.
.Lscan:
    cmp byte ptr [rbx], 0
    je .Lsummary
    mov rdi, rbx
    call read_syllable
    test eax, eax
    jz .Lskip
    inc r12d
    # 원래 유니코드 코드 포인트를 출력용으로 보존하고 eax에는 AC00 기준 음절 번호를 만든다.
    mov r10d, eax
    sub eax, S_BASE

    # 음절 번호 = (초성 번호 * 21 + 중성 번호) * 28 + 종성 번호
    xor edx, edx
    mov ecx, FINAL_COUNT
    # 먼저 28로 나누면 나머지는 종성 번호, 몫은 초성과 중성 번호를 합친 값이다.
    div ecx
    test edx, edx
    jz .Lno_final
    inc r13d
# 종성 번호에 UTF-8 자모 3바이트 길이를 곱해 대응하는 종성 문자열을 고른다.
.Lno_final:
    lea r9, [rip + finals]
    lea edx, [rdx + rdx*2]
    add r9, rdx

    xor edx, edx
    # 앞에서 얻은 몫을 21로 나눈 몫이 초성 번호, 나머지가 중성 번호다.
    mov ecx, MEDIAL_COUNT
    div ecx
    lea r8, [rip + medials]
    lea edx, [rdx + rdx*2]
    add r8, rdx
    lea rcx, [rip + initials]
    # 초성 번호*3은 초성 테이블의 UTF-8 바이트 오프셋이다.
    lea eax, [rax + rax*2]
    add rcx, rax

    # printf에는 현재 원래 글자, 코드 포인트, 초성, 중성, 종성 주소가 순서대로 들어간다.
    mov edx, r10d
    mov rsi, rbx
    lea rdi, [rip + row]
    xor eax, eax
    call printf@PLT
    add rbx, 3
    jmp .Lscan
# 현재 위치가 분석 대상이 아니면 한 바이트씩 전진하여 다음 가능한 시작 위치를 찾는다.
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
# 현대 한글 완성형의 UTF-8은 3바이트이며 선행 바이트는 EA~ED 범위에 있다.
read_syllable:
    movzx eax, byte ptr [rdi]
    cmp eax, 0xEA
    jb .Lother
    cmp eax, 0xED
    ja .Lother
    # 선행 바이트의 상위 표시 비트를 빼고 데이터 비트 4개만 남긴다.
    and eax, 15
    movzx edx, byte ptr [rdi + 1]
    # 후속 바이트 0x80~0xBF에서 0x80을 빼 데이터 0~63을 구한다. 범위를 벗어나면 실패한다.
    sub edx, 0x80
    cmp edx, 63
    ja .Lother
    # UTF-8 후속 바이트마다 데이터 6비트를 이어 붙여 코드 포인트를 재구성한다.
    shl eax, 6
    or eax, edx
    movzx edx, byte ptr [rdi + 2]
    sub edx, 0x80
    cmp edx, 63
    ja .Lother
    shl eax, 6
    or eax, edx
    # 선행 및 후속 바이트 형식이 맞더라도 한글 완성형 코드 포인트 범위인지 최종 검사한다.
    cmp eax, S_BASE
    jb .Lother
    cmp eax, S_LAST
    ja .Lother
    ret
.Lother:
    xor eax, eax
    ret
.size read_syllable, .-read_syllable
# 링커에 실행 가능한 스택이 필요하지 않음을 알려 주는 메타데이터다.
.section .note.GNU-stack,"",@progbits
