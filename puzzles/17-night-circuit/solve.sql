-- SQLite. Rows of the cost matrix are directed edges.
WITH RECURSIVE
matrix(src, a,b,c,d,e,f,g) AS (VALUES
    ('A',0,9,2,14,8,2,5),
    ('B',5,0,5,4,2,12,13),
    ('C',10,7,0,7,16,7,16),
    ('D',13,6,13,0,11,9,11),
    ('E',6,4,12,4,0,6,15),
    ('F',15,2,17,4,4,0,16),
    ('G',3,12,12,12,11,6,0)
),
edges(src,dst,weight) AS (
    SELECT src,'A',a FROM matrix UNION ALL SELECT src,'B',b FROM matrix
    UNION ALL SELECT src,'C',c FROM matrix UNION ALL SELECT src,'D',d FROM matrix
    UNION ALL SELECT src,'E',e FROM matrix UNION ALL SELECT src,'F',f FROM matrix
    UNION ALL SELECT src,'G',g FROM matrix
),
tours(last,path,total) AS (
    SELECT 'A','A',0
    UNION ALL
    SELECT e.dst,t.path||e.dst,t.total+e.weight
    FROM tours AS t JOIN edges AS e ON t.last=e.src
    WHERE instr(t.path,e.dst)=0
      AND (e.dst!='E' OR instr(t.path,'B')>0)
      AND (e.dst!='D' OR instr(t.path,'F')>0)
      AND (t.last||e.dst) NOT IN ('CG','GC')
)
SELECT (total+weight)||' '||path||'A'
FROM tours JOIN edges ON last=src
WHERE length(path)=7 AND dst='A'
ORDER BY total+weight,path LIMIT 1;
