// [화물 적재] 12개 화물의 모든 부분집합을 검사하여 유효한 네 화물 조합 중 가치 합이 가장 큰 해를 찾는다.
"use strict";
const weight=[6,4,8,5,3,7,2,9,4,6,5,3];
const value=[13,8,18,11,6,17,4,20,10,14,12,7];
// Set의 원소는 우선 화물 및 냉장 화물의 0부터 시작하는 인덱스다.
const priority=new Set([2,5,7]);
const chilled=new Set([1,4,6,11]);

function solve() {
  let best=null;
  // Scan every subset, keeping only legal four-box manifests.
  // 각 화물을 비트 하나로 표현하므로 1<<weight.length가 전체 부분집합 수다.
  for (let mask=0;mask<(1<<weight.length);mask++) {
    const ids=[];
    // 비트가 켜진 인덱스만 ids 배열에 모은다. 4개가 아닌 후보는 바로 건너뛴다.
    for (let i=0;i<weight.length;i++) if (mask&(1<<i)) ids.push(i);
    if (ids.length!==4) continue;
    // reduce는 선택 인덱스들의 무게를 누적하고, some은 조건을 만족하는 원소가 최소 하나 있는지 검사한다.
    const w=ids.reduce((s,i)=>s+weight[i],0);
    if (w>20 || !ids.some(i=>priority.has(i)) || !ids.some(i=>chilled.has(i))) continue;
    // 조건을 통과한 화물들의 가치 합을 계산하여 최고 기록이 나왔을 때만 객체를 갱신한다.
    const v=ids.reduce((s,i)=>s+value[i],0);
    if (!best || v>best.v) best={v,w,ids};
  }
  return best;
}
const best=solve();
// 문자 코드 65(A)에 화물 인덱스를 더해 A~L로 표시하고 전개 문법으로 출력 배열을 구성한다.
console.log(best ? [best.v,best.w,...best.ids.map(i=>String.fromCharCode(65+i))].join(" ") : "NO SOLUTION");
