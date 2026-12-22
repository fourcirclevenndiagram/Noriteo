// [전등 끄기] 첫 행의 누름 조합을 열거한 뒤 한 행씩 불을 끄는 강제 선택 방식으로 최소 누름 수를 찾는다.
"use strict";
const initial = [[0,1,0,1],[0,1,1,0],[1,1,0,0],[1,0,0,0]];
// delta는 자기 자신과 상하좌우 다섯 칸을 나타내는 변화량이다.
const delta = [[0,0],[-1,0],[1,0],[0,-1],[0,1]];
function solve(grid) {
  const n = grid.length;
  let best = null;
  // n개의 첫 행 버튼에서 누름 여부를 비트로 표현하면 2^n개 조합이 나온다.
  for (let mask=0; mask<(1<<n); mask++) {
    // 각 시도마다 map과 전개 문법으로 행 배열까지 복사한다. 원본 보드를 직접 바꾸지 않는다.
    const board = grid.map(row=>[...row]);
    const moves = [];
    // press는 현재 시도의 board와 moves에 접근하는 클로저다. 누른 좌표는 1부터 시작하도록 기록한다.
    const press = (r,c) => {
      moves.push([r+1,c+1]);
      for (const [dr,dc] of delta) {
        const y=r+dr,x=c+dc;
        // 범위 안의 전등만 XOR 1로 반전한다.
        if (y>=0 && y<n && x>=0 && x<n) board[y][x] ^= 1;
      }
    };
    // 마스크에서 해당 열 비트가 켜진 경우에만 첫 행 버튼을 누른다.
    for (let c=0;c<n;c++) if (mask&(1<<c)) press(0,c);
    // To turn off a lamp in the previous row, press directly below it.
    // 이전 행에서 켜진 전등마다 바로 아래를 누르면 그 전등을 끈다. 이후 행은 더 이상 앞쪽 행에 영향을 줄 수 없다.
    for (let r=1;r<n;r++) for (let c=0;c<n;c++)
      if (board[r-1][c]) press(r,c);
    // 마지막 행의 모든 값이 0이고 더 적게 눌렀을 때만 최솟값을 갱신한다.
    if (board[n-1].every(v=>v===0) && (best===null || moves.length<best.length))
      best=moves;
  }
  return best;
}
const best=solve(initial);
// 삼항 연산자로 실패 또는 누름 횟수와 좌표 목록을 출력한다.
console.log(best===null ? "NO SOLUTION" : [best.length,...best.map(p=>p.join(","))].join(" "));
