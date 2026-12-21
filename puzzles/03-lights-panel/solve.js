"use strict";
const initial = [[0,1,0,1],[0,1,1,0],[1,1,0,0],[1,0,0,0]];
const delta = [[0,0],[-1,0],[1,0],[0,-1],[0,1]];
function solve(grid) {
  const n = grid.length;
  let best = null;
  for (let mask=0; mask<(1<<n); mask++) {
    const board = grid.map(row=>[...row]);
    const moves = [];
    const press = (r,c) => {
      moves.push([r+1,c+1]);
      for (const [dr,dc] of delta) {
        const y=r+dr,x=c+dc;
        if (y>=0 && y<n && x>=0 && x<n) board[y][x] ^= 1;
      }
    };
    for (let c=0;c<n;c++) if (mask&(1<<c)) press(0,c);
    // To turn off a lamp in the previous row, press directly below it.
    for (let r=1;r<n;r++) for (let c=0;c<n;c++)
      if (board[r-1][c]) press(r,c);
    if (board[n-1].every(v=>v===0) && (best===null || moves.length<best.length))
      best=moves;
  }
  return best;
}
const best=solve(initial);
console.log(best===null ? "NO SOLUTION" : [best.length,...best.map(p=>p.join(","))].join(" "));
