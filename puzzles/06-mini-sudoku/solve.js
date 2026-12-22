// [미니 스도쿠] 4×4 판의 빈 칸(0)을 골라 1~4를 배치하는 재귀 백트래킹으로 해를 찾는다.
"use strict";
// 한 줄 배열의 인덱스는 행*4+열이다. 기존 숫자가 있는 자리는 재귀 과정에서 바꾸지 않는다.
const board=[1,2,0,4,0,4,1,0,0,1,4,0,4,0,0,1];
function search() {
  // indexOf(0)은 처음 나타나는 빈 칸의 인덱스를 돌려준다. -1이면 모든 칸이 채워진 상태다.
  const i=board.indexOf(0);
  if(i===-1) {
    // Array.from으로 네 행을 만들고 slice로 각 행을 잘라 문자열을 조립하여 출력한다.
    console.log(Array.from({length:4},(_,r)=>board.slice(r*4,r*4+4).join("")).join(" "));
    return;
  }
  // 인덱스 i에서 몫은 행, 나머지는 열이다. JS 나눗셈은 실수를 반환하므로 Math.floor로 몫을 구한다.
  const r=Math.floor(i/4),c=i%4;
  for(let n=1;n<=4;n++) {
    let ok=true;
    for(let j=0;j<4;j++) {
      // 2×2 구역의 시작 행·열을 찾아 j/2의 몫과 j%2로 구역의 네 칸을 방문한다.
      const box=(Math.floor(r/2)*2+Math.floor(j/2))*4+Math.floor(c/2)*2+j%2;
      // 같은 행, 열 또는 구역에 n이 있으면 배치 불가능하므로 ok를 false로 바꾼다.
      if(board[r*4+j]===n||board[j*4+c]===n||board[box]===n) ok=false;
    }
    // n을 대입해 재귀 호출한 후 반드시 0으로 되돌려 다음 숫자를 검사한다.
    if(ok){board[i]=n;search();board[i]=0;}
  }
}
search();
