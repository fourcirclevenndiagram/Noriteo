# 06 · 네 조각 스도쿠 — Mini Sudoku

![문제 카드](puzzle.png)

4×4 격자의 빈칸을 1~4로 채워라. 각 행·열과 굵은 선으로 구분한 2×2 블록에 1~4가 한 번씩 등장해야 한다.

```
1 2 . 4
. 4 1 .
. 1 4 .
4 . . 1
```

## 풀이
빈칸에서 가능한 수만 넣고 재귀 백트래킹한다. 정답은 행 단위로 출력한다.

<details><summary>예상 출력</summary>

```
1234 3412 2143 4321
```

</details>

## 실행 (이 디렉터리에서)

- Python: `python3 solve.py`
- Perl: `perl solve.pl`
- C: `gcc -std=c11 -O2 -Wall -Wextra solve.c -o /tmp/solver-c && /tmp/solver-c`
- JavaScript: `node solve.js`
- Tcl: `tclsh solve.tcl`
