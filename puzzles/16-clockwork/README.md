# 16 · 어긋난 시계탑 / Clockwork

[전체 퍼즐](../README.md) · [원본 이미지 열기](puzzle.png)

![어긋난 시계탑 문제 카드](puzzle.png)

## 문제

다섯 시계가 모두 0에서 동시에 출발했다. 경과 시간은 1분부터 5,000분까지의 정수다. 정상 시계의 숫자는 매분 1씩 커지며 주기에 도달하면 0으로 돌아간다. 예를 들어 주기가 5분이면 표시 순서는 0, 1, 2, 3, 4, 0, …이다.

| 시계 | A | B | C | D | E |
|---|---:|---:|---:|---:|---:|
| 주기(분) | 5 | 7 | 9 | 11 | 13 |
| 현재 표시 | 4 | 6 | 1 | 8 | 9 |

정확히 한 시계만 지금 정상값과 다른 숫자를 가리킨다. 경과 시간과 틀린 시계를 찾아라.

**출력 형식**  경과 시간(분)과 시계 이름을 한 줄에 출력한다.

<details>
<summary>힌트 보기</summary>

한 대가 틀렸다고 가정할 때 나머지 네 대가 맞아야 하고, 틀렸다고 가정한 한 대는 실제로 정상값과 달라야 한다.

</details>

<details>
<summary>정답과 풀이 보기</summary>

```text
4969 E
```

경과 시간을 각 주기로 나눈 나머지와 현재 표시를 비교한다. 1,504분이면 다섯 시계가 모두 맞아서 제외된다. 4,969분일 때 나머지는 4, 6, 1, 8, 3이므로 E만 다르다. 범위 안에 다른 답은 없다. C++은 정상이라고 가정한 시계의 주기 간격으로 후보 시간을 좁힌다.

</details>

## 풀이 코드

아래 명령은 이 폴더에서 실행한다. 각 프로그램에 문제 데이터가 들어 있어 별도 입력은 필요 없다.

| 언어 | 실행 명령 |
|---|---|
| [C++](solve.cpp) | `g++ -std=c++17 -O2 -Wall -Wextra solve.cpp -o solver-cpp && ./solver-cpp` |
| [JavaScript](solve.js) | `node solve.js` |
| [Perl](solve.pl) | `perl solve.pl` |
| [jq](solve.jq) | `jq -nr -f solve.jq` |
| [PostScript](solve.ps) | `gs -q -dSAFER -dNODISPLAY -dBATCH -dNOPAUSE -f solve.ps` |

PostScript 풀이는 Ghostscript로 실행한다. 문서를 인쇄하지 않고 터미널에 답을 출력한다.
