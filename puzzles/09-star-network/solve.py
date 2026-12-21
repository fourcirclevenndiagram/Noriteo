from heapq import heappush,heappop
edges=[("A","B",4),("A","C",2),("A","D",8),("B","C",1),("B","E",7),
       ("C","D",3),("C","E",6),("D","E",2),("D","F",5),("E","F",1),
       ("E","G",4),("F","G",2)]
graph={v:[] for v in "ABCDEFG"}
for a,b,w in edges:
    graph[a].append((b,w));graph[b].append((a,w))
heap=[(0,"A","A")];dist={"A":0}
while heap:
    cost,node,path=heappop(heap)
    if cost!=dist[node]:continue
    if node=="G":
        print(cost,path);break
    for v,w in graph[node]:
        if cost+w<dist.get(v,float("inf")):
            dist[v]=cost+w;heappush(heap,(cost+w,v,path+v))
else:
    print("NO PATH")
