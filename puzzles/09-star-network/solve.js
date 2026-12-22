"use strict";
// 별 네트워크: 간선별 비용을 합산했을 때 A→G 최단 경로를 다익스트라 알고리즘으로 탐색한다.
const edges=[["A","B",4],["A","C",2],["A","D",8],["B","C",1],["B","E",7],
["C","D",3],["C","E",6],["D","E",2],["D","F",5],["E","F",1],["E","G",4],["F","G",2]];
// 문자열을 펼쳐 정점 배열을 만들고 Object.fromEntries로 각 정점의 인접 리스트를 초기화한다.
const vertices=[..."ABCDEFG"],g=Object.fromEntries(vertices.map(v=>[v,[]]));
// 구조 분해 할당으로 간선을 꺼내 양방향 인접 리스트에 등록한다.
for(const [a,b,w] of edges){g[a].push([b,w]);g[b].push([a,w]);}
// dist는 알려진 최소 비용, path는 경로 문자열, visited는 최소 비용이 확정된 정점을 기록한다.
const dist={A:0},path={A:"A"},visited=new Set();
while(true){
  // 아직 미확정이며 도달 가능한 정점만 추려 현재 비용 기준으로 정렬하고 최솟값을 선택한다.
  const u=vertices.filter(v=>!visited.has(v)&&v in dist).sort((a,b)=>dist[a]-dist[b])[0];
  if(!u){console.log("NO PATH");break;}
  // 양의 가중치이므로 현재 최소 비용 정점은 이후 개선될 수 없다. G이면 결과를 출력한다.
  if(u==="G"){console.log(dist[u],path[u]);break;}
  visited.add(u);
  for(const [v,w] of g[u]){
    // ?? 연산자는 아직 값이 없는 정점에 Infinity를 적용한다. 더 저렴한 경로만 거리와 경로를 갱신한다.
    if(dist[u]+w<(dist[v]??Infinity)){dist[v]=dist[u]+w;path[v]=path[u]+v;}
  }
}
