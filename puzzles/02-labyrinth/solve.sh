#!/usr/bin/env bash
# [미로] Bash 배열과 산술식만으로 BFS를 구현한다. -e/-u/pipefail은 실패한 명령·미정의 변수·파이프라인 오류를 놓치지 않도록 한다.
set -euo pipefail
# 인덱스 배열의 각 요소는 미로 한 줄이다. #은 벽이며 S와 G는 출발점과 목표점이다.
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
# ${#maze[@]}는 원소 개수, ${#maze[0]}는 첫 행 문자열 길이다.
h=${#maze[@]}
w=${#maze[0]}
# 상하좌우 방향의 행·열 변화량과 이동 문자를 같은 번호로 대응시킨다.
dr=(-1 0 1 0)
dc=(0 1 0 -1)
direction=(U R D L)
# Bash의 인덱스 배열을 큐와 방문 표시, 경로 저장에 사용한다. 행×너비+열로 칸을 정수 하나에 표현한다.
declare -a queue seen paths
for ((r=0;r<h;r++)); do
    for ((c=0;c<w;c++)); do
        # ${maze[r]:c:1}은 r번째 행에서 c번째 위치의 문자 한 개를 얻는 부분 문자열 문법이다.
        if [[ ${maze[r]:c:1} == S ]]; then start=$((r*w+c)); fi
    done
done
# 시작점을 방문 처리하고 빈 경로와 함께 큐에 등록한다.
queue=("$start")
seen[start]=1
paths[start]=''
# Visit each tile at most once, in increasing distance from S.
# head가 증가하는 순서대로 큐에서 읽는다. 새 원소는 뒤쪽에 붙여 가장 가까운 칸부터 처리한다.
for ((head=0;head<${#queue[@]};head++)); do
    u=${queue[head]}
    if [[ ${maze[u/w]:u%w:1} == G ]]; then
        path=${paths[u]}
        printf '%d %s\n' "${#path}" "$path"
        exit 0
    fi
    # 네 방향의 이웃을 계산한 뒤 범위를 넘거나 벽인 칸은 continue로 건너뛴다.
    for ((k=0;k<4;k++)); do
        r=$((u/w+dr[k]))
        c=$((u%w+dc[k]))
        ((r>=0 && r<h && c>=0 && c<w)) || continue
        [[ ${maze[r]:c:1} != '#' ]] || continue
        v=$((r*w+c))
        # ${seen[v]:-0}은 배열 원소가 비어 있거나 없으면 0을 대신 사용하는 확장 문법이다.
        [[ ${seen[v]:-0} == 0 ]] || continue
        # 발견 즉시 방문 표시 후 경로에 방향 문자를 덧붙이고 큐 뒤에 추가한다.
        seen[v]=1
        paths[v]="${paths[u]}${direction[k]}"
        queue+=("$v")
    done
done
echo "NO PATH"
