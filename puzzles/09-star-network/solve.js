"use strict";
const edges=[["A","B",4],["A","C",2],["A","D",8],["B","C",1],["B","E",7],
["C","D",3],["C","E",6],["D","E",2],["D","F",5],["E","F",1],["E","G",4],["F","G",2]];
const vertices=[..."ABCDEFG"],g=Object.fromEntries(vertices.map(v=>[v,[]]));
for(const [a,b,w] of edges){g[a].push([b,w]);g[b].push([a,w]);}
const dist={A:0},path={A:"A"},visited=new Set();
while(true){
  const u=vertices.filter(v=>!visited.has(v)&&v in dist).sort((a,b)=>dist[a]-dist[b])[0];
  if(!u){console.log("NO PATH");break;}
  if(u==="G"){console.log(dist[u],path[u]);break;}
  visited.add(u);
  for(const [v,w] of g[u]){
    if(dist[u]+w<(dist[v]??Infinity)){dist[v]=dist[u]+w;path[v]=path[u]+v;}
  }
}
