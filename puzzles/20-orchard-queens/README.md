# 20 · 여덟 구역의 퀸 / Orchard Queens

[전체 퍼즐](../README.md) · [원본 이미지 열기](puzzle.png)

![여덟 구역의 퀸 문제 카드](puzzle.png)

## 문제

8×8 격자의 각 칸에는 구역을 나타내는 글자가 있다. 다음 세 조건을 모두 지키면서 퀸 여덟 개를 놓아라.

1. 각 행과 열에 정확히 하나씩 놓는다.
2. A~H 각 구역에 정확히 하나씩 놓는다.
3. 길이와 관계없이 같은 대각선 위에 두 퀸을 놓을 수 없다. 구역 경계는 공격을 막지 않는다.

```text
DDDEEHHH
DDDEEHHH
GGGAHHHH
GGAAAHFF
GAAAAFFF
AAAAAFFB
AAACCCBB
ACCCCCCB
```

**출력 형식**  위에서부터 각 행에 놓인 퀸의 열 번호를 이어 쓴다. 맨 왼쪽 열은 1번이다.

<details>
<summary>힌트 보기</summary>

한 행에 하나씩 놓아 보자. 같은 대각선의 칸들은 행 번호와 열 번호의 합 또는 차가 같다.

</details>

<details>
<summary>정답과 풀이 보기</summary>

```text
52617483
```

각 행에서 이미 사용한 열, 구역, 두 종류의 대각선을 제외한다. 후보가 없을 때 직전 행으로 돌아간다. 일반적인 8퀸 배치 중 이 구역 조건을 통과하는 경우는 하나이며, 위에서부터 사용한 구역은 E, D, H, G, F, A, B, C다.

</details>

## 풀이 코드

아래 명령은 이 폴더에서 실행한다. 각 프로그램에 문제 데이터가 들어 있어 별도 입력은 필요 없다.

| 언어 | 실행 명령 |
|---|---|
| [C](solve.c) | `gcc -std=c11 -O2 -Wall -Wextra solve.c -o solver-c && ./solver-c` |
| [C++](solve.cpp) | `g++ -std=c++17 -O2 -Wall -Wextra solve.cpp -o solver-cpp && ./solver-cpp` |
| [JavaScript](solve.js) | `node solve.js` |
| [Tcl](solve.tcl) | `tclsh solve.tcl` |
| [AWK](solve.awk) | `awk -f solve.awk` |
