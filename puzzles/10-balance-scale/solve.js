"use strict";
const weights=[2,5,9,14,23];
let best=null;
function search(i,sum,signs){
  if(i===weights.length){
    if(sum!==29)return;
    const n=signs.filter(x=>x!==0).length;
    if(!best||n<best.n)best={n,signs:[...signs]};
    return;
  }
  for(let sign=-1;sign<=1;sign++)search(i+1,sum+sign*weights[i],[...signs,sign]);
}
search(0,0,[]);
console.log(best?[best.n,...best.signs].join(" "):"NO SOLUTION");
