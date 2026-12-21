# 08 · 도미노 정원 — Domino Garden

![문제 카드](puzzle.png)

4×4 정원 중 (2행 2열), (2행 3열)은 돌이 있어 덮을 수 없다. 나머지 칸을 1×2 또는 2×1 도미노 7개로 빈틈없이 덮는 서로 다른 배치의 개수를 찾아라. 도미노는 서로 구분하지 않으며 겹치거나 밖으로 나갈 수 없다. 격자 좌표 기준으로 다른 배치를 세며 회전·대칭을 따로 센다.

```
....
.##.
....
....
```

## 풀이
비어 있는 첫 칸에 가능한 가로·세로 타일을 놓고 재귀 탐색한다. 같은 배치를 여러 순서로 세지 않는다.

<details><summary>예상 출력</summary>

```
6
```

</details>

## 실행 (이 디렉터리에서)

- Perl: `perl solve.pl`
- C: `gcc -std=c11 -O2 -Wall -Wextra solve.c -o /tmp/solver-c && /tmp/solver-c`
- Python: `python3 solve.py`
- JavaScript: `node solve.js`
- AWK: `awk -f solve.awk`
