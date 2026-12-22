#!/usr/bin/env bash
# [전등 끄기] 첫 행 버튼 네 개의 조합을 탐색하고 이후 행의 버튼을 강제로 결정하여 최소 해를 찾는다.
set -euo pipefail

# 4×4 보드를 길이 16의 1차원 배열로 펼친다. 0은 꺼짐, 1은 켜짐이다.
initial=(0 1 0 1  0 1 1 0  1 1 0 0  1 0 0 0)
dr=(0 -1 1 0 0)
dc=(0 0 0 -1 1)
# 16개 버튼을 각각 최대 한 번 누르는 문제이므로 best_count=17은 해를 발견하지 못한 초기 상태다.
best_count=17
best_moves=()

# Toggle the pressed tile and every orthogonal neighbour.
# press 함수는 누름 좌표를 1부터 시작하도록 기록하고 현재 칸 및 네 이웃을 반전한다.
press() {
    local r=$1 c=$2 k y x idx
    moves+=("$((r+1)),$((c+1))")
    for ((k=0;k<5;k++)); do
        y=$((r+dr[k]))
        x=$((c+dc[k]))
        # 범위 안일 때만 4×행+열로 1차원 인덱스를 만들고 1-기존값으로 반전한다.
        ((y>=0 && y<4 && x>=0 && x<4)) || continue
        idx=$((4*y+x))
        board[idx]=$((1-board[idx]))
    done
    return 0
}

# 첫 행 버튼의 누름 여부를 4비트 마스크로 표현해 총 16개 경우를 시도한다.
for ((mask=0;mask<16;mask++)); do
    # 각 시도마다 초기 배열과 빈 이동 기록을 준비한다. "${initial[@]}"는 모든 원소를 각각 보존하며 확장한다.
    board=("${initial[@]}")
    moves=()
    for ((c=0;c<4;c++)); do
        if ((mask & (1<<c))); then press 0 "$c"; fi
    done
    # A still-lit tile above dictates a press in the current row.
    # 앞 행이 켜져 있으면 바로 아래 버튼을 눌러야 하므로 나머지 행에서 별도의 분기 탐색이 필요 없다.
    for ((r=1;r<4;r++)); do
        for ((c=0;c<4;c++)); do
            if ((board[(r-1)*4+c])); then press "$r" "$c"; fi
        done
    done
    # 마지막 행까지 모두 꺼졌는지 합계로 판단하고 기존 최솟값보다 작은 경우에만 기록한다.
    if ((board[12]+board[13]+board[14]+board[15]==0 && ${#moves[@]}<best_count)); then
        best_count=${#moves[@]}
        best_moves=("${moves[@]}")
    fi
done
# 17이 남아 있으면 해가 없다. 그렇지 않으면 최소 횟수와 누름 순서를 출력한다.
if ((best_count==17)); then
    echo "NO SOLUTION"
else
    printf '%d' "$best_count"
    for move in "${best_moves[@]}"; do printf ' %s' "$move"; done
    printf '\n'
fi
