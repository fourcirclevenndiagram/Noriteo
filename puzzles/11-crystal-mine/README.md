# 11 · 수정 광산 — Crystal Mine

![문제 카드](puzzle.png)

왼쪽 위에서 오른쪽 아래까지 오른쪽(R)이나 아래(D)로만 한 칸씩 이동한다. 지나가는 칸의 수정을 모두 얻으며 시작·도착 칸도 포함한다. 얻을 수 있는 수정의 최대 합과 경로를 찾아라.

```
4 8 1 3 5
3 2 9 2 4
7 1 6 8 2
2 5 4 3 9
6 2 7 1 5
```

## 풀이
동적 계획법으로 각 칸까지의 최대 합과 경로를 저장한다. C++ 구현은 메모이제이션 재귀를 사용한다.

<details><summary>예상 출력</summary>

```
54 RDRDRDRD
```

</details>

## 실행 (이 디렉터리에서)

- C: `gcc -std=c11 -O2 -Wall -Wextra solve.c -o /tmp/solver-c && /tmp/solver-c`
- C++: `g++ -std=c++17 -O2 -Wall -Wextra solve.cpp -o /tmp/solver-cpp && /tmp/solver-cpp`
- Perl: `perl solve.pl`
- JavaScript: `node solve.js`
- Lua: `lua solve.lua  # 또는 texlua solve.lua`
