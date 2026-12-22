"use strict";
// 수정 광산: 오른쪽 또는 아래로 이동하며 모을 수 있는 최대 수정 합과 이동 경로를 DP로 구한다.
const grid=[[4,8,1,3,5],[3,2,9,2,4],[7,1,6,8,2],[2,5,4,3,9],[6,2,7,1,5]];
// Array.from의 콜백으로 각 행을 독립 배열로 만든다(같은 객체의 참조를 공유하지 않음).
const dp=Array.from({length:5},()=>Array(5));
// 행 우선 순회로 이전 칸인 위/왼쪽의 최적 결과가 새 칸보다 먼저 준비된다.
for(let r=0;r<5;r++)for(let c=0;c<5;c++){
  // 출발점은 해당 칸의 값으로 초기화하고 이동 경로는 비워 둔다.
  if(!r&&!c){dp[r][c]={value:grid[r][c],path:""};continue;}
  // 도달 가능한 이전 칸의 값 및 D(위에서), R(왼쪽에서) 이동을 붙인 경로를 후보로 저장한다.
  const options=[];
  if(r)options.push({value:dp[r-1][c].value,path:dp[r-1][c].path+"D"});
  if(c)options.push({value:dp[r][c-1].value,path:dp[r][c-1].path+"R"});
  // 점수 내림차순 정렬로 가장 좋은 이전 칸을 고르고 현재 수정 값을 더한다.
  const best=options.sort((a,b)=>b.value-a.value)[0];
  dp[r][c]={value:best.value+grid[r][c],path:best.path};
}
// 목표 칸에 저장한 최대값과 경로를 출력한다.
console.log(dp[4][4].value,dp[4][4].path);
