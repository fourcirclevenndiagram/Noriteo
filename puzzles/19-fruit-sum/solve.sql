-- Fruit Sum: 숫자 0~9의 테이블을 여러 번 결합해 치환 숫자를 탐색하는 SQLite 풀이이다.
-- SQLite integer division extracts columns. M must be the carry 1.
-- VALUES로 0~9 값을 담은 임시 테이블(CTE)을 만든다.
WITH digits(d) AS (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)),
-- digits의 여러 별칭을 교차 결합해 L,I,E,K,W를 선택하고 각 과일을 자릿값으로 계산한다.
pairs AS (
    SELECT l.d AS l, i.d AS i, 1 AS m, e.d AS e, k.d AS k, w.d AS w,
           1000*l.d + 100*i.d + 10 + e.d AS lime,
           1000*k.d + 101*i.d + 10*w.d AS kiwi
    FROM digits l, digits i, digits e, digits k, digits w
    -- 앞자리 크기 조건과 KIWI의 마지막 두 자리 WI가 4의 배수라는 조건으로 후보를 줄인다.
    WHERE l.d > k.d AND k.d > 0 AND (10*w.d+i.d)%4 = 0
),
-- 합을 구하고 SQLite 정수 나눗셈 및 나머지 연산으로 O,N을 얻는다.
sums AS (
    SELECT *, lime+kiwi AS total, (lime+kiwi)/10%10 AS o, (lime+kiwi)%10 AS n
    FROM pairs
)
SELECT lime || ' + ' || kiwi || ' = ' || total
FROM sums
-- MEL 부분이 일치해야 하며 NOT IN 조건으로 모든 문자에 서로 다른 숫자를 강제한다.
WHERE total/100 = 100*m+10*e+l
  AND i NOT IN (l,m) AND l<>m
  AND e NOT IN (l,i,m) AND k NOT IN (l,i,m,e)
  AND w NOT IN (l,i,m,e,k) AND o NOT IN (l,i,m,e,k,w)
  AND n NOT IN (l,i,m,e,k,w,o);
