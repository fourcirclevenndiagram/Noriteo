# 03 · 빛의 패널 — Lights Panel

![문제 카드](puzzle.png)

아래 4×4 패널에서 1은 켜진 램프, 0은 꺼진 램프다.

```
0101
0110
1100
1000
```

버튼을 한 번 누르면 그 칸과 상하좌우의 이웃 램프가 반전된다. 패널 밖은 무시한다. **가장 적은 횟수로 모든 램프를 꺼라.**

## 풀이
첫째 행의 누름 여부 16가지만 시도하면 나머지 행의 누름 위치가 결정된다. 위 행에 아직 켜진 램프가 있다면 바로 아래 버튼을 눌러야 하기 때문이다. C++은 별도로 모든 65,536가지 누름 집합을 비트 마스크로 탐색하여 최솟값을 검증한다.

출력은 누름 횟수와 1부터 시작하는 행,열 좌표다.

<details><summary>예상 출력</summary>

```
4 1,1 1,2 1,3 3,1
```

</details>

## 실행

- Bash: `bash solve.sh`
- AWK: `awk -f solve.awk`
- Perl: `perl solve.pl`
- C++: `g++ -std=c++17 -O2 -Wall -Wextra solve.cpp -o /tmp/lights-cpp && /tmp/lights-cpp`
- JavaScript: `node solve.js`
