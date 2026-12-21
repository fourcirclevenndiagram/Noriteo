-- SQLite: enumerate simple paths with a recursive common table expression.
WITH RECURSIVE
edges(a,b,w) AS (VALUES
 ('A','B',4),('A','C',2),('A','D',8),('B','C',1),('B','E',7),
 ('C','D',3),('C','E',6),('D','E',2),('D','F',5),('E','F',1),
 ('E','G',4),('F','G',2)
),
roads(a,b,w) AS (
 SELECT a,b,w FROM edges UNION ALL SELECT b,a,w FROM edges
),
paths(node, cost, path) AS (
 SELECT 'A',0,'A'
 UNION ALL
 SELECT r.b,p.cost+r.w,p.path||r.b
 FROM paths p JOIN roads r ON r.a=p.node
 WHERE instr(p.path,r.b)=0 AND p.node<>'G'
)
SELECT cost||' '||path AS answer
FROM paths WHERE node='G' ORDER BY cost,path LIMIT 1;
