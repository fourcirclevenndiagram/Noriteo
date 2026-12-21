# 05 · 마블레이스 결승선 — Marble Finish

![문제 카드](puzzle.png)

여섯 공 A, B, C, D, E, F가 동순위 없이 경기를 마쳤다. 다음 증언은 모두 사실이다. 1등부터 6등까지 순서대로 찾아라.

- C는 A보다 정확히 두 순위 뒤에 있다.
- B는 E보다 먼저 골인했다.
- D는 F의 바로 앞 순위다.
- A는 1등이 아니다.
- B는 D보다 먼저 골인했다.
- E는 C보다 먼저 골인했다.
- F는 C보다 늦게 골인했다.

## 풀이
여섯 공의 순열은 6! = 720가지다. 각 순열에서 공들의 순위 위치를 구해 모든 증언을 검사한다. 재귀 백트래킹과 표준 순열 열거 도구를 비교한다. C와 JavaScript에서는 A가 첫 순위라면 탐색을 미리 중단한다.

<details><summary>예상 출력 (1등 → 6등)</summary>

```
BAECDF
```

</details>

## 실행

- C++: `g++ -std=c++17 -O2 -Wall -Wextra solve.cpp -o /tmp/marble-cpp && /tmp/marble-cpp`
- C: `gcc -std=c11 -O2 -Wall -Wextra solve.c -o /tmp/marble-c && /tmp/marble-c`
- Python: `python3 solve.py`
- Perl: `perl solve.pl`
- JavaScript: `node solve.js`
