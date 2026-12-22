#!/usr/bin/env zsh
# Zsh uses 1-based arrays and arithmetic expressions for row masks.
# 숨은 모자이크: 행별 블록 길이와 열별 단서를 만족하는 5×5 비트 마스크 배치를 재귀적으로 찾는다.
typeset -a lens=(3 2 3 2 3) clues=(1 31 111 13 1) rows

# 열 단서를 검사한다. Zsh의 산술 배열 첨자는 기본적으로 1부터 시작하므로 행은 1~5이다.
valid() {
    local -i c r run
    local got
    for ((c=0;c<5;c++)); do
        got="";run=0
        # 6번째는 가상의 0으로 처리해 마지막 행까지 이어진 1을 확실히 기록한다.
        for ((r=1;r<=6;r++)); do
            # 산술 조건에서 행 마스크의 c번째 비트가 1이면 연속 길이를 증가시킨다. 아니면 현재 블록을 문자열에 기록한다.
            if ((r<=5 && (rows[r] & (1<<c)))); then
                ((run++))
            elif ((run)); then
                got+=$run;run=0
            fi
        done
        # 실제 연속 길이 문자열이 해당 열 단서와 다르면 1(실패 코드)을 반환한다.
        [[ $got == ${clues[c+1]} ]] || return 1
    done
    return 0
}
# 재귀에서 r은 1부터 시작하는 현재 행, s는 0부터 세는 블록 시작 열이다.
search() {
    local -i r=$1 s y x
    local -a output
    local bits
    # 모든 행이 채워졌으면 valid가 성공 상태(0)를 반환할 때만 출력한다.
    if ((r==6)); then
        if valid; then
            for ((y=1;y<=5;y++)); do
                bits=""
                for ((x=0;x<5;x++)); do bits+=$(( (rows[y]>>x)&1 )); done
                output+=("$bits")
            done
            # 확장 플래그 (j: :)는 출력 배열의 원소를 공백으로 연결한다. -r은 역슬래시 해석을 막는다.
            print -r -- "${(j: :)output}"
        fi
        return
    fi
    # 행 길이만큼 1로 채운 마스크를 s만큼 왼쪽 이동하여 지정한 연속 블록을 만든다.
    for ((s=0;s<=5-lens[r];s++)); do
        rows[r]=$(( ((1<<lens[r])-1)<<s ))
        search $((r+1))
    done
}
search 1
