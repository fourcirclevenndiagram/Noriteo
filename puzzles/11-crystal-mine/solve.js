"use strict";
const grid=[[4,8,1,3,5],[3,2,9,2,4],[7,1,6,8,2],[2,5,4,3,9],[6,2,7,1,5]];
const dp=Array.from({length:5},()=>Array(5));
for(let r=0;r<5;r++)for(let c=0;c<5;c++){
  if(!r&&!c){dp[r][c]={value:grid[r][c],path:""};continue;}
  const options=[];
  if(r)options.push({value:dp[r-1][c].value,path:dp[r-1][c].path+"D"});
  if(c)options.push({value:dp[r][c-1].value,path:dp[r][c-1].path+"R"});
  const best=options.sort((a,b)=>b.value-a.value)[0];
  dp[r][c]={value:best.value+grid[r][c],path:best.path};
}
console.log(dp[4][4].value,dp[4][4].path);
