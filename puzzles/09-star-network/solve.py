# 별 네트워크: 최소 힙으로 방문 순서를 관리하는 다익스트라 최단 경로 알고리즘이다.
from heapq import heappush,heappop
edges=[("A","B",4),("A","C",2),("A","D",8),("B","C",1),("B","E",7),
       ("C","D",3),("C","E",6),("D","E",2),("D","F",5),("E","F",1),
       ("E","G",4),("F","G",2)]
# 딕셔너리 컴프리헨션으로 정점별 인접 리스트를 만든 뒤 양방향 연결을 등록한다.
graph={v:[] for v in "ABCDEFG"}
for a,b,w in edges:
    graph[a].append((b,w));graph[b].append((a,w))
# 힙의 튜플은 (누적 비용, 현재 정점, 경로) 순서다. dist는 지금까지 발견한 최단 거리만 보관한다.
heap=[(0,"A","A")];dist={"A":0}
while heap:
    # heappop은 비용이 최소인 상태를 꺼낸다. 최신 dist와 다른 비용은 오래된 후보이므로 건너뛴다.
    cost,node,path=heappop(heap)
    if cost!=dist[node]:continue
    # 간선 비용이 양수라 목적지를 최소 힙에서 꺼내면 최단 경로가 확정된다.
    if node=="G":
        print(cost,path);break
    for v,w in graph[node]:
        # 없는 정점은 무한대 비용으로 간주하고 기존보다 짧은 경로만 큐에 추가한다.
        if cost+w<dist.get(v,float("inf")):
            dist[v]=cost+w;heappush(heap,(cost+w,v,path+v))
# while의 else는 break로 종료되지 않고 힙이 빌 때만 실행된다. 목적지 미도달을 나타낸다.
else:
    print("NO PATH")
