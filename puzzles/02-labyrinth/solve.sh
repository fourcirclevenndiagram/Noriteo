#!/usr/bin/env bash
set -euo pipefail
maze=(
    '###########'
    '#S..#....G#'
    '#.#.#.###.#'
    '#.#...#...#'
    '#.###.#.#.#'
    '#.....#.#.#'
    '###.###.#.#'
    '#.........#'
    '###########'
)
h=${#maze[@]}
w=${#maze[0]}
dr=(-1 0 1 0)
dc=(0 1 0 -1)
direction=(U R D L)
declare -a queue seen paths
for ((r=0;r<h;r++)); do
    for ((c=0;c<w;c++)); do
        if [[ ${maze[r]:c:1} == S ]]; then start=$((r*w+c)); fi
    done
done
queue=("$start")
seen[start]=1
paths[start]=''
# Visit each tile at most once, in increasing distance from S.
for ((head=0;head<${#queue[@]};head++)); do
    u=${queue[head]}
    if [[ ${maze[u/w]:u%w:1} == G ]]; then
        path=${paths[u]}
        printf '%d %s\n' "${#path}" "$path"
        exit 0
    fi
    for ((k=0;k<4;k++)); do
        r=$((u/w+dr[k]))
        c=$((u%w+dc[k]))
        ((r>=0 && r<h && c>=0 && c<w)) || continue
        [[ ${maze[r]:c:1} != '#' ]] || continue
        v=$((r*w+c))
        [[ ${seen[v]:-0} == 0 ]] || continue
        seen[v]=1
        paths[v]="${paths[u]}${direction[k]}"
        queue+=("$v")
    done
done
echo "NO PATH"
