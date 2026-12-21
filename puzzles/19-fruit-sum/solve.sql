-- SQLite integer division extracts columns. M must be the carry 1.
WITH digits(d) AS (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)),
pairs AS (
    SELECT l.d AS l, i.d AS i, 1 AS m, e.d AS e, k.d AS k, w.d AS w,
           1000*l.d + 100*i.d + 10 + e.d AS lime,
           1000*k.d + 101*i.d + 10*w.d AS kiwi
    FROM digits l, digits i, digits e, digits k, digits w
    WHERE l.d > k.d AND k.d > 0 AND (10*w.d+i.d)%4 = 0
),
sums AS (
    SELECT *, lime+kiwi AS total, (lime+kiwi)/10%10 AS o, (lime+kiwi)%10 AS n
    FROM pairs
)
SELECT lime || ' + ' || kiwi || ' = ' || total
FROM sums
WHERE total/100 = 100*m+10*e+l
  AND i NOT IN (l,m) AND l<>m
  AND e NOT IN (l,i,m) AND k NOT IN (l,i,m,e)
  AND w NOT IN (l,i,m,e,k) AND o NOT IN (l,i,m,e,k,w)
  AND n NOT IN (l,i,m,e,k,w,o);
