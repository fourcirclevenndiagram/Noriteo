"use strict";
const cap=[10,7,3],start=[10,0,0],goal="5,5,0";
const queue=[{s:start,path:[]}],seen=new Set([start.join(",")]);
let result=null;
for(let h=0;h<queue.length;h++){
  const {s,path}=queue[h];
  if(s.join(",")===goal){result=path;break;}
  for(let i=0;i<3;i++)for(let j=0;j<3;j++){
    if(i===j)continue;
    const amount=Math.min(s[i],cap[j]-s[j]);
    if(!amount)continue;
    const t=[...s];t[i]-=amount;t[j]+=amount;
    const key=t.join(",");if(seen.has(key))continue;
    seen.add(key);queue.push({s:t,path:[...path,"ABC"[i]+"ABC"[j]]});
  }
}
console.log(result?[result.length,...result].join(" "):"NO SOLUTION");
