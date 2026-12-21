# 17 · 야간 체크포인트 / Night Circuit

[전체 퍼즐](../README.md) · [원본 이미지 열기](puzzle.png)

![야간 체크포인트 문제 카드](puzzle.png)

## 문제

A에서 출발해 B~G를 각각 정확히 한 번 방문하고 마지막에 A로 돌아온다. 각 구간의 시간을 더해 최소 총시간과 경로를 구하라.

1. B를 E보다 먼저 방문한다.
2. F를 D보다 먼저 방문한다.
3. C→G와 G→C 구간은 사용할 수 없다.

표의 행은 출발지, 열은 도착지다. 시간 단위는 초이며 방향에 따라 다를 수 있다.

| 출발 / 도착 | A | B | C | D | E | F | G |
|---|---:|---:|---:|---:|---:|---:|---:|
| A | – | 9 | 2 | 14 | 8 | 2 | 5 |
| B | 5 | – | 5 | 4 | 2 | 12 | 13 |
| C | 10 | 7 | – | 7 | 16 | 7 | 16 |
| D | 13 | 6 | 13 | – | 11 | 9 | 11 |
| E | 6 | 4 | 12 | 4 | – | 6 | 15 |
| F | 15 | 2 | 17 | 4 | 4 | – | 16 |
| G | 3 | 12 | 12 | 12 | 11 | 6 | – |

**출력 형식**  최소 시간과 출발·도착 A를 포함한 전체 경로를 출력한다.

<details>
<summary>힌트 보기</summary>

다음 지점을 고를 때 E와 D에 들어갈 자격이 있는지 먼저 확인한다. 마지막 지점에서 A로 돌아오는 비용도 남겨 둔다.

</details>

<details>
<summary>정답과 풀이 보기</summary>

```text
31 ACFBEDGA
```

중간 여섯 지점의 순열을 모두 검사하거나 불가능한 순서를 즉시 제외한다. 이 경로의 구간별 시간은 2 + 7 + 2 + 2 + 4 + 11 + 3 = 31초다. 그다음으로 빠른 경로는 35초다. SQLite는 재귀 CTE로 허용되는 경로를 확장한다.

</details>

## 풀이 코드

아래 명령은 이 폴더에서 실행한다. 각 프로그램에 문제 데이터가 들어 있어 별도 입력은 필요 없다.

| 언어 | 실행 명령 |
|---|---|
| [C](solve.c) | `gcc -std=c11 -O2 -Wall -Wextra solve.c -o solver-c && ./solver-c` |
| [C++](solve.cpp) | `g++ -std=c++17 -O2 -Wall -Wextra solve.cpp -o solver-cpp && ./solver-cpp` |
| [Perl](solve.pl) | `perl solve.pl` |
| [AWK](solve.awk) | `awk -f solve.awk` |
| [SQLite SQL](solve.sql) | `sqlite3 :memory: < solve.sql` |

SQLite 명령줄 도구가 없다면 Python 표준 라이브러리로 같은 SQL 파일을 실행할 수 있다.

```sh
python3 -c "import sqlite3; print(sqlite3.connect(':memory:').execute(open('solve.sql').read()).fetchone()[0])"
```
