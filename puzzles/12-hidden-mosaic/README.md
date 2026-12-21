# 12 · 숨은 모자이크 — Hidden Mosaic

![문제 카드](puzzle.png)

5×5 격자를 검은색과 빈칸으로 채워라. 숫자는 연속된 검은 칸 묶음의 길이다. 여러 숫자는 순서대로 배치되며 묶음 사이에는 최소 한 칸의 빈칸이 있어야 한다.

- 행(위→아래): 3 / 2 / 3 / 2 / 3
- 열(왼→오른쪽): 1 / 3,1 / 1,1,1 / 1,3 / 1

## 풀이
각 행의 가능한 연속 블록 위치를 열거하고 모든 열의 연속 길이가 단서와 일치하는지 검사한다. 1은 채움, 0은 빈칸이다.

<details><summary>예상 출력</summary>

```
01110 11000 01110 00011 01110
```

</details>

## 실행 (이 디렉터리에서)

- C: `gcc -std=c11 -O2 -Wall -Wextra solve.c -o /tmp/solver-c && /tmp/solver-c`
- Python: `python3 solve.py`
- C++: `g++ -std=c++17 -O2 -Wall -Wextra solve.cpp -o /tmp/solver-cpp && /tmp/solver-cpp`
- Perl: `perl solve.pl`
- Zsh: `zsh -f solve.zsh`
