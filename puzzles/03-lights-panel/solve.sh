#!/usr/bin/env bash
set -euo pipefail

initial=(0 1 0 1  0 1 1 0  1 1 0 0  1 0 0 0)
dr=(0 -1 1 0 0)
dc=(0 0 0 -1 1)
best_count=17
best_moves=()

# Toggle the pressed tile and every orthogonal neighbour.
press() {
    local r=$1 c=$2 k y x idx
    moves+=("$((r+1)),$((c+1))")
    for ((k=0;k<5;k++)); do
        y=$((r+dr[k]))
        x=$((c+dc[k]))
        ((y>=0 && y<4 && x>=0 && x<4)) || continue
        idx=$((4*y+x))
        board[idx]=$((1-board[idx]))
    done
    return 0
}

for ((mask=0;mask<16;mask++)); do
    board=("${initial[@]}")
    moves=()
    for ((c=0;c<4;c++)); do
        if ((mask & (1<<c))); then press 0 "$c"; fi
    done
    # A still-lit tile above dictates a press in the current row.
    for ((r=1;r<4;r++)); do
        for ((c=0;c<4;c++)); do
            if ((board[(r-1)*4+c])); then press "$r" "$c"; fi
        done
    done
    if ((board[12]+board[13]+board[14]+board[15]==0 && ${#moves[@]}<best_count)); then
        best_count=${#moves[@]}
        best_moves=("${moves[@]}")
    fi
done
if ((best_count==17)); then
    echo "NO SOLUTION"
else
    printf '%d' "$best_count"
    for move in "${best_moves[@]}"; do printf ' %s' "$move"; done
    printf '\n'
fi
