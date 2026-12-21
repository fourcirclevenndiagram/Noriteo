# 04 · 청과 화물 배정 — Cargo Manifest

![문제 카드](puzzle.png)

트럭에 아래 12상자 중 정확히 4상자를 실어라. 총무게는 20kg 이하여야 하며, 긴급 배송(P)과 냉장 품목(C)을 각각 적어도 하나 포함해야 한다. 총점이 가장 높은 조합을 찾아라.

| 상자 | 무게(kg) | 점수 | 분류 |
|---|---:|---:|---|
| A | 6 | 13 | 일반 |
| B | 4 | 8 | C |
| C | 8 | 18 | P |
| D | 5 | 11 | 일반 |
| E | 3 | 6 | C |
| F | 7 | 17 | P |
| G | 2 | 4 | C |
| H | 9 | 20 | P |
| I | 4 | 10 | 일반 |
| J | 6 | 14 | 일반 |
| K | 5 | 12 | 일반 |
| L | 3 | 7 | C |

## 풀이
조건을 만족하는 조합을 모두 검사하고 최대 점수를 선택한다. 직접 조합 생성, 비트 마스크, 재귀 백트래킹을 비교할 수 있다. C++은 무게 초과와 남은 상자 부족을 조기에 잘라내는 방식이다.

출력: 총점, 총무게, 상자 ID 4개.

<details><summary>예상 출력</summary>

```
48 20 F I J L
```

</details>

## 실행

- Python: `python3 solve.py`
- JavaScript: `node solve.js`
- AWK: `awk -f solve.awk`
- C: `gcc -std=c11 -O2 -Wall -Wextra solve.c -o /tmp/cargo-c && /tmp/cargo-c`
- C++: `g++ -std=c++17 -O2 -Wall -Wextra solve.cpp -o /tmp/cargo-cpp && /tmp/cargo-cpp`
