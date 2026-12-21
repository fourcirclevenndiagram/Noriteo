"use strict";
const weight=[6,4,8,5,3,7,2,9,4,6,5,3];
const value=[13,8,18,11,6,17,4,20,10,14,12,7];
const priority=new Set([2,5,7]);
const chilled=new Set([1,4,6,11]);

function solve() {
  let best=null;
  // Scan every subset, keeping only legal four-box manifests.
  for (let mask=0;mask<(1<<weight.length);mask++) {
    const ids=[];
    for (let i=0;i<weight.length;i++) if (mask&(1<<i)) ids.push(i);
    if (ids.length!==4) continue;
    const w=ids.reduce((s,i)=>s+weight[i],0);
    if (w>20 || !ids.some(i=>priority.has(i)) || !ids.some(i=>chilled.has(i))) continue;
    const v=ids.reduce((s,i)=>s+value[i],0);
    if (!best || v>best.v) best={v,w,ids};
  }
  return best;
}
const best=solve();
console.log(best ? [best.v,best.w,...best.ids.map(i=>String.fromCharCode(65+i))].join(" ") : "NO SOLUTION");
