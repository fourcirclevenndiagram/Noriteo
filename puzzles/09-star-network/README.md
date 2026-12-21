# 09 · 별빛 네트워크 — Star Network

![문제 카드](puzzle.png)

A에서 G까지 최소 비용으로 이동해라. 모든 길은 양방향이고 비용은 양수다.

| 연결 | 비용 | 연결 | 비용 |
|---|---:|---|---:|
| A–B | 4 | A–C | 2 |
| A–D | 8 | B–C | 1 |
| B–E | 7 | C–D | 3 |
| C–E | 6 | D–E | 2 |
| D–F | 5 | E–F | 1 |
| E–G | 4 | F–G | 2 |

## 풀이
일반 언어는 다익스트라 알고리즘을 사용한다. SQL은 재귀 CTE로 단순 경로를 열거하고 비용순 정렬한다. 출력은 최소 비용과 경로다.

<details><summary>예상 출력</summary>

```
10 ACDEFG
```

</details>

## 실행 (이 디렉터리에서)

- JavaScript: `node solve.js`
- C++: `g++ -std=c++17 -O2 -Wall -Wextra solve.cpp -o /tmp/solver-cpp && /tmp/solver-cpp`
- Perl: `perl solve.pl`
- Python: `python3 solve.py`
- SQLite SQL: `sqlite3 :memory: < solve.sql`

SQLite CLI가 없다면 Python 표준 라이브러리로 같은 SQL 문장을 실행할 수 있다.

```sh
python3 -c "import sqlite3; print(sqlite3.connect(':memory:').execute(open('solve.sql').read()).fetchone()[0])"
```
