-- Night Circuit: SQLite 재귀 CTE로 모든 유효 순회를 생성하고 최저 비용 경로를 뽑는다.
-- SQLite. Rows of the cost matrix are directed edges.
WITH RECURSIVE
-- VALUES로 출발 정점별 7개 열의 비용을 임시 테이블처럼 구성한다.
matrix(src, a,b,c,d,e,f,g) AS (VALUES
    ('A',0,9,2,14,8,2,5),
    ('B',5,0,5,4,2,12,13),
    ('C',10,7,0,7,16,7,16),
    ('D',13,6,13,0,11,9,11),
    ('E',6,4,12,4,0,6,15),
    ('F',15,2,17,4,4,0,16),
    ('G',3,12,12,12,11,6,0)
),
-- UNION ALL을 사용해 가로 비용 행렬을 (출발, 도착, 가중치) 간선 목록으로 변환한다.
edges(src,dst,weight) AS (
    SELECT src,'A',a FROM matrix UNION ALL SELECT src,'B',b FROM matrix
    UNION ALL SELECT src,'C',c FROM matrix UNION ALL SELECT src,'D',d FROM matrix
    UNION ALL SELECT src,'E',e FROM matrix UNION ALL SELECT src,'F',f FROM matrix
    UNION ALL SELECT src,'G',g FROM matrix
),
-- 초기 행은 A와 비용 0이다. 재귀 항목은 현재 마지막 정점에서 나가는 간선을 JOIN한다.
tours(last,path,total) AS (
    SELECT 'A','A',0
    UNION ALL
    SELECT e.dst,t.path||e.dst,t.total+e.weight
    FROM tours AS t JOIN edges AS e ON t.last=e.src
    -- instr이 0이면 미방문이다. E 전에 B, D 전에 F, CG/GC 금지 조건도 적용한다.
    WHERE instr(t.path,e.dst)=0
      AND (e.dst!='E' OR instr(t.path,'B')>0)
      AND (e.dst!='D' OR instr(t.path,'F')>0)
      AND (t.last||e.dst) NOT IN ('CG','GC')
)
-- 7개 정점을 방문한 경로에서 A 복귀 간선을 붙여 총 비용을 계산한다. ORDER BY와 LIMIT 1로 최솟값 선택.
SELECT (total+weight)||' '||path||'A'
FROM tours JOIN edges ON last=src
WHERE length(path)=7 AND dst='A'
ORDER BY total+weight,path LIMIT 1;
