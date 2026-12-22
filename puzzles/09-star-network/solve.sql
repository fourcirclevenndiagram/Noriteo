-- SQLite: enumerate simple paths with a recursive common table expression.
-- 별 네트워크: SQL 재귀 CTE로 A에서 출발하는 모든 단순 경로를 열거하여 최소 비용을 선택한다.
WITH RECURSIVE
-- VALUES는 두 정점과 가중치의 간선 테이블을 즉석에서 구성한다.
edges(a,b,w) AS (VALUES
 ('A','B',4),('A','C',2),('A','D',8),('B','C',1),('B','E',7),
 ('C','D',3),('C','E',6),('D','E',2),('D','F',5),('E','F',1),
 ('E','G',4),('F','G',2)
),
-- UNION ALL로 반대 방향 간선을 추가하여 양방향 도로로 표현한다.
roads(a,b,w) AS (
 SELECT a,b,w FROM edges UNION ALL SELECT b,a,w FROM edges
),
-- 재귀 CTE는 현재 정점, 누적 비용, 경로 문자열을 열로 갖는다. 첫 SELECT는 재귀의 시작점이다.
paths(node, cost, path) AS (
 SELECT 'A',0,'A'
 UNION ALL
 -- 현재 정점에서 연결된 간선을 JOIN하여 도착 정점, 갱신 비용, 이어 붙인 경로를 만든다.
 SELECT r.b,p.cost+r.w,p.path||r.b
 FROM paths p JOIN roads r ON r.a=p.node
 -- instr가 0인 경우 아직 경로에 없는 정점이다. 순환을 막고, 목적지에 도착하면 확장을 중단한다.
 WHERE instr(p.path,r.b)=0 AND p.node<>'G'
)
-- G에 도착한 경로만 비용 오름차순으로 정렬하고 LIMIT 1로 최솟값을 선택한다(동점은 경로순).
SELECT cost||' '||path AS answer
FROM paths WHERE node='G' ORDER BY cost,path LIMIT 1;
