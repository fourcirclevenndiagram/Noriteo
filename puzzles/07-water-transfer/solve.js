// [물 옮기기] 물통 세 개의 수량을 상태로 삼고 BFS로 목표 상태에 이르는 최소 이동을 구한다.
"use strict";
// cap은 각 물통의 최대 용량이다. 시작 수량은 [10,0,0], 목표는 [5,5,0]의 문자열 표현이다.
const cap=[10,7,3],start=[10,0,0],goal="5,5,0";
// 큐는 상태 배열과 이동 목록 객체를 저장하며, seen은 쉼표 구분 키의 집합이다.
const queue=[{s:start,path:[]}],seen=new Set([start.join(",")]);
let result=null;
// 읽는 인덱스 h를 증가시키는 FIFO 큐다. 처음 만나는 목표의 경로는 다른 모든 경로보다 길지 않다.
for(let h=0;h<queue.length;h++){
  const {s,path}=queue[h];
  if(s.join(",")===goal){result=path;break;}
  // 서로 다른 두 물통을 출발·목적 물통으로 고른다.
  for(let i=0;i<3;i++)for(let j=0;j<3;j++){
    if(i===j)continue;
    // 붓는 양은 출발 용량의 현재 수량과 도착 물통의 남은 공간 중 작은 값으로 정한다.
    const amount=Math.min(s[i],cap[j]-s[j]);
    if(!amount)continue;
    // 전개 문법으로 기존 수량을 복제한 뒤 같은 양을 빼고 더해 총량을 보존한다.
    const t=[...s];t[i]-=amount;t[j]+=amount;
    // 같은 상태를 또 방문하는 것을 방지하며, 새 상태에 이전 경로와 이동 이름을 결합해 큐에 넣는다.
    const key=t.join(",");if(seen.has(key))continue;
    seen.add(key);queue.push({s:t,path:[...path,"ABC"[i]+"ABC"[j]]});
  }
}
// 최단 경로를 찾으면 횟수와 이동 목록을 출력하고 발견하지 못하면 NO SOLUTION을 출력한다.
console.log(result?[result.length,...result].join(" "):"NO SOLUTION");
