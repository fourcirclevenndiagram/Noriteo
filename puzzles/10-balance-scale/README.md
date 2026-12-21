# 10 · 양팔 저울 — Balance Scale

![문제 카드](puzzle.png)

왼쪽 접시에 29g짜리 물건이 있다. 2g, 5g, 9g, 14g, 23g 추를 각각 최대 한 번 사용할 수 있으며 양쪽 접시에 자유롭게 놓을 수 있다. 평형을 만드는 최소 추 개수와 각 추의 위치를 찾아라.

출력의 부호는 추를 왼쪽(-1), 사용하지 않음(0), 오른쪽(+1)으로 나타낸다.

## 풀이
각 추의 세 가지 배치를 탐색하여 합이 29인 조합 중 추 개수가 최소인 것을 선택한다. GNU x86-64 어셈블리는 3진수 열거를 직접 구현했다.

<details><summary>예상 출력</summary>

```
4 1 -1 1 0 1
```

</details>

## 실행 (이 디렉터리에서)

- C++: `g++ -std=c++17 -O2 -Wall -Wextra solve.cpp -o /tmp/solver-cpp && /tmp/solver-cpp`
- Python: `python3 solve.py`
- JavaScript: `node solve.js`
- Perl: `perl solve.pl`
- x86-64 Assembly: `gcc -no-pie solve.s -o /tmp/solver-asm && /tmp/solver-asm`

어셈블리 구현은 Linux x86-64, GNU assembler, SysV ABI 및 libc를 대상으로 한다.
