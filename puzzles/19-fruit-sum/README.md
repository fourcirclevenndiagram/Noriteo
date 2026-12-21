# 19 · 사라진 과일 가격표 / Fruit Sum

[전체 퍼즐](../README.md) · [원본 이미지 열기](puzzle.png)

![사라진 과일 가격표 문제 카드](puzzle.png)

## 문제

가격표의 여덟 글자 L, I, M, E, K, W, O, N은 각각 0~9 중 서로 다른 숫자다. 같은 글자는 어느 위치에서나 같은 숫자로 읽는다. 다음 조건을 모두 만족하는 식을 완성하라.

```text
LIME
+  KIWI
-------
  MELON
```

- L, K, M은 0이 아니다.
- L은 K보다 크다.
- KIWI는 4의 배수다.

**출력 형식**  숫자로 바꾼 덧셈식을 출력한다.

<details>
<summary>힌트 보기</summary>

네 자리 수 두 개의 합이 다섯 자리라면 맨 앞자리 M은 무엇일까? KIWI가 4의 배수인지는 마지막 두 자리로 판단할 수 있다.

</details>

<details>
<summary>정답과 풀이 보기</summary>

```text
8415 + 7424 = 15839
```

가장 왼쪽으로 넘어간 올림은 1이므로 M = 1이다. L, K, I, W, E를 고른 뒤 더한 값의 앞 세 자리가 MEL인지 검사한다. 끝 두 자리에서 O와 N을 얻고 여덟 숫자가 전부 다른지 확인하면 유일한 식이 남는다.

</details>

## 풀이 코드

아래 명령은 이 폴더에서 실행한다. 각 프로그램에 문제 데이터가 들어 있어 별도 입력은 필요 없다.

| 언어 | 실행 명령 |
|---|---|
| [C++](solve.cpp) | `g++ -std=c++17 -O2 -Wall -Wextra solve.cpp -o solver-cpp && ./solver-cpp` |
| [JavaScript](solve.js) | `node solve.js` |
| [Perl](solve.pl) | `perl solve.pl` |
| [jq](solve.jq) | `jq -nr -f solve.jq` |
| [SQLite SQL](solve.sql) | `sqlite3 :memory: < solve.sql` |

SQLite 명령줄 도구가 없다면 Python 표준 라이브러리로 같은 SQL 파일을 실행할 수 있다.

```sh
python3 -c "import sqlite3; print(sqlite3.connect(':memory:').execute(open('solve.sql').read()).fetchone()[0])"
```
