# 13 · 빙하 금고 / Frost Vault

[전체 퍼즐](../README.md) · [원본 이미지 열기](puzzle.png)

![빙하 금고 문제 카드](puzzle.png)

## 문제

세 보석을 모두 모은 상태로 G에 멈추는 가장 짧은 밀기 순서를 찾아라.

- S에서 출발한다. 매번 상하좌우 중 한 방향을 정해 벽 바로 앞까지 미끄러진다.
- 미끄러지는 도중에는 멈추거나 방향을 바꿀 수 없다. 이동한 칸 수와 관계없이 한 번 밀면 1회다.
- a, b, c는 순서 없이 지나가기만 해도 얻는 보석이다. 같은 칸은 다시 방문해도 된다.
- `#`은 벽, `.`은 얼음이다. 보석을 다 모으기 전에도 G를 지날 수 있다.

```text
#########
#S..#..##
###...c##
#....a#.#
##......#
##.b.#.##
##......#
##.#...G#
#########
```

**출력 형식**  최소 밀기 횟수와 경로를 출력한다. U는 위, D는 아래, L은 왼쪽, R은 오른쪽이다.

<details>
<summary>힌트 보기</summary>

같은 위치에 멈췄더라도 이미 모은 보석에 따라 이후의 최선이 달라진다.

</details>

<details>
<summary>정답과 풀이 보기</summary>

```text
12 RDLURURDLDRD
```

멈춘 칸과 보석 세 개의 획득 여부를 묶어 하나의 상태로 둔다. 각 방향으로 벽까지 이동하면서 중간의 보석도 기록한다. 한 번 미는 비용이 모두 같으므로 BFS로 처음 만나는 완성 상태가 최단이다. 이 지도에서는 최단 경로가 하나다.

</details>

## 풀이 코드

아래 명령은 이 폴더에서 실행한다. 각 프로그램에 문제 데이터가 들어 있어 별도 입력은 필요 없다.

| 언어 | 실행 명령 |
|---|---|
| [Python](solve.py) | `python3 solve.py` |
| [C](solve.c) | `gcc -std=c11 -O2 -Wall -Wextra solve.c -o solver-c && ./solver-c` |
| [C++](solve.cpp) | `g++ -std=c++17 -O2 -Wall -Wextra solve.cpp -o solver-cpp && ./solver-cpp` |
| [Tcl](solve.tcl) | `tclsh solve.tcl` |
| [Lua](solve.lua) | `lua solve.lua` |

Lua는 5.3 이상에서 실행한다. TeX Live 환경에서는 `texlua solve.lua`로도 실행할 수 있다.
