"use strict";
function count(mask){
  if(mask===65535)return 1;
  let i=0;while(mask&(1<<i))i++;
  let total=0;
  // Cover the first empty square, so no tiling is counted twice.
  for(const j of [i%4<3?i+1:-1,i<12?i+4:-1])
    if(j>=0&&!(mask&(1<<j)))total+=count(mask|(1<<i)|(1<<j));
  return total;
}
console.log(count((1<<5)|(1<<6)));
