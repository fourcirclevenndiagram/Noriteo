# 01 · 시계공의 금고 — Clock Vault

![문제 카드](puzzle.png)

오래된 시계공의 금고는 다섯 자리 숫자 ABCDE를 요구한다.

- A는 0이 아니다. 모든 숫자는 서로 다르다.
- A + B + C + D + E = 23
- A = 2 × E
- B = D + 3
- C = A − D
- 전체 암호는 17의 배수다.

조건을 모두 만족하는 암호를 찾아라.

## 풀이
서로 다른 숫자의 순열 또는 가능한 다섯 자리 정수를 검사한다. C++ 구현은 세 식을 대입하여 D와 E만 탐색한다. 정답을 미리 소스에 넣지 않고 조건을 직접 평가한다.

<details><summary>예상 출력</summary>

```
68153
```

</details>

## 실행 (이 디렉터리에서)

- Perl: `perl solve.pl`
- C: `gcc -std=c11 -O2 -Wall -Wextra solve.c -o /tmp/clock-c && /tmp/clock-c`
- Python: `python3 solve.py`
- C++: `g++ -std=c++17 -O2 -Wall -Wextra solve.cpp -o /tmp/clock-cpp && /tmp/clock-cpp`
- JavaScript: `node solve.js`
