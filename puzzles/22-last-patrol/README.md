# 22 · 마지막 순찰 / Last Patrol

[전체 퍼즐](../README.md) · [원본 이미지 열기](puzzle.png)

![마지막 순찰 문제 카드](puzzle.png)

## 문제

S에서 출발해 G에서 순찰을 끝낸다. 모든 조건을 만족하는 경로 중 방향 전환이 가장 적은 경로를 찾아라.

- 한 번에 상하좌우로 한 칸씩 움직인다. `#`은 벽이다.
- S, G, 번호가 적힌 칸을 포함하여 벽이 아닌 모든 칸을 정확히 한 번씩 지나야 한다.
- 검문소는 반드시 1, 2, 3, 4 순서로 밟는다.
- 직전 이동과 방향이 달라질 때마다 회전 1회다. 첫 이동은 회전으로 세지 않는다.

```text
S.....
..#1..
.2....
...#..
...3..
G4....
```

**출력 형식**  최소 회전 수와 전체 이동 순서를 출력한다. U는 위, R은 오른쪽, D는 아래, L은 왼쪽이다.

<details>
<summary>힌트 보기</summary>

모든 유효 경로의 길이는 같다. 꺾이는 횟수를 줄이려면 남은 칸을 한 덩어리로 유지하고 긴 직선을 어디에 둘지 생각해 보자.

</details>

<details>
<summary>정답과 풀이 보기</summary>

```text
12 RRRDDLDLUULDDDRRRRUUUURDDDDDLLLLL
```

방문한 칸, 다음 검문소, 직전 방향과 누적 회전 수를 관리한다. 이미 지난 칸이나 순서가 다른 검문소에는 진입하지 않는다. 모든 칸을 밟기 전에 G에 도착한 경로는 버린다. 34칸을 한 번씩 밟는 유효 경로 48개 중 12회만 꺾는 경로는 하나다. 이를 구간별로 읽으면 오른쪽 3, 아래 2, 왼쪽 1, 아래 1, 왼쪽 1, 위 2, 왼쪽 1, 아래 3, 오른쪽 4, 위 4, 오른쪽 1, 아래 5, 왼쪽 5칸이다.

</details>

## 풀이 코드

아래 명령은 이 폴더에서 실행한다. 각 프로그램에 문제 데이터가 들어 있어 별도 입력은 필요 없다.

| 언어 | 실행 명령 |
|---|---|
| [Python](solve.py) | `python3 solve.py` |
| [C++](solve.cpp) | `g++ -std=c++17 -O2 -Wall -Wextra solve.cpp -o solver-cpp && ./solver-cpp` |
| [Perl](solve.pl) | `perl solve.pl` |
| [Lua](solve.lua) | `lua solve.lua` |
| [AWK](solve.awk) | `awk -f solve.awk` |

Lua는 5.3 이상에서 실행한다. TeX Live 환경에서는 `texlua solve.lua`로도 실행할 수 있다.
