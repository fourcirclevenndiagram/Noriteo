# 02 · 지하 미로 — Labyrinth

![문제 카드](puzzle.png)

`S`에서 `G`까지 최단 경로를 찾아라. `#`은 벽, `.`은 통로이며 상하좌우로만 움직인다. 한 칸 이동에는 비용 1이 든다.

```
###########
#S..#....G#
#.#.#.###.#
#.#...#...#
#.###.#.#.#
#.....#.#.#
###.###.#.#
#.........#
###########
```

## 풀이
너비 우선 탐색(BFS)으로 거리가 짧은 칸부터 방문한다. 모든 구현은 U(위), R(오른쪽), D(아래), L(왼쪽) 순서로 이웃을 탐색하고, 최단 경로의 길이와 이동 문자를 출력한다.

<details><summary>예상 출력</summary>

```
12 RRDDRRUURRRR
```

</details>

## 실행

- JavaScript: `node solve.js`
- C: `gcc -std=c11 -O2 -Wall -Wextra solve.c -o /tmp/maze-c && /tmp/maze-c`
- Bash: `bash solve.sh`
- Python: `python3 solve.py`
- AWK: `awk -f solve.awk`
