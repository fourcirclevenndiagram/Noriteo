# 07 · 물통의 절반 — Water Transfer

![문제 카드](puzzle.png)

용량이 각각 10L, 7L, 3L인 물통 A, B, C가 있다. 처음에는 A만 10L로 가득 차 있다. 물을 옮길 땐 출발 통이 비거나 도착 통이 가득 찰 때까지 붓는다. 물을 버리거나 더 받을 수 없다. A와 B에 5L씩, C에는 0L를 담기까지의 최소 붓기 횟수와 순서를 찾아라.

## 풀이
각 물통의 양을 상태로 하는 너비 우선 탐색(BFS). 출력의 AB는 A에서 B로 물을 붓는 동작이다. 순서는 A→B→C 인덱스 순으로 탐색한다.

<details><summary>예상 출력</summary>

```
9 AB BC CA BC CA BC AB BC CA
```

</details>

## 실행 (이 디렉터리에서)

- Python: `python3 solve.py`
- Perl: `perl solve.pl`
- JavaScript: `node solve.js`
- C: `gcc -std=c11 -O2 -Wall -Wextra solve.c -o /tmp/solver-c && /tmp/solver-c`
- jq: `jq -n -r -f solve.jq`
