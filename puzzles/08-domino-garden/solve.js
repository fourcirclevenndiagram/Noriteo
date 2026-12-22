"use strict";
// 16비트 정수 mask에서 각 비트는 칸의 점유 여부를 나타낸다. 재귀로 전체 배치 수를 센다.
function count(mask){
  // 모든 비트가 1이면 완성된 배치 하나. ===는 자료형까지 비교하는 엄격한 동등 연산자다.
  if(mask===65535)return 1;
  // 처음 빈 칸을 선택하면 도미노를 놓는 순서가 달라도 같은 덮기가 중복 집계되지 않는다.
  let i=0;while(mask&(1<<i))i++;
  let total=0;
  // Cover the first empty square, so no tiling is counted twice.
  // 삼항 연산으로 오른쪽/아래 후보를 생성하며, 보드 밖 후보에는 -1을 넣는다.
  for(const j of [i%4<3?i+1:-1,i<12?i+4:-1])
    // 비트 AND로 빈 칸인지 검사한 뒤 OR로 점유 비트를 설정한다. 정수는 값으로 전달된다.
    if(j>=0&&!(mask&(1<<j)))total+=count(mask|(1<<i)|(1<<j));
  return total;
}
// 행 우선 인덱스 5와 6을 장애물로 설정한 경우의 수를 출력한다.
console.log(count((1<<5)|(1<<6)));
