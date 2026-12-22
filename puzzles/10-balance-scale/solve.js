"use strict";
// 양팔 저울: 5개 추를 각각 -1, 0, +1로 선택하여 차이 29를 만족하는 배치 중 사용 수를 최소화한다.
const weights=[2,5,9,14,23];
let best=null;
// i는 다음 추의 인덱스, sum은 현재 차이, signs는 지금까지 선택한 부호 배열이다.
function search(i,sum,signs){
  // 모든 추의 선택이 완료되면 목표 합 29인지 확인한다.
  if(i===weights.length){
    if(sum!==29)return;
    // filter로 0이 아닌 부호만 남겨 실제 사용한 추의 개수를 센다.
    const n=signs.filter(x=>x!==0).length;
    // 더 적은 수를 사용하는 해가 발견되면 펼침 연산자(...)로 복사한 배치를 저장한다.
    if(!best||n<best.n)best={n,signs:[...signs]};
    return;
  }
  // 각 추에 세 가지 선택으로 재귀한다. 새 배열을 전달하므로 다른 가지의 상태가 섞이지 않는다.
  for(let sign=-1;sign<=1;sign++)search(i+1,sum+sign*weights[i],[...signs,sign]);
}
search(0,0,[]);
// 삼항 연산자는 최선 배치가 있으면 개수와 부호를 공백으로, 없으면 실패 메시지를 출력한다.
console.log(best?[best.n,...best.signs].join(" "):"NO SOLUTION");
