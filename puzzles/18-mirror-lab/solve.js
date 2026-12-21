"use strict";
// Mirrors are numbered in row-major order. Store their linear indices.
const cells = [6,7,8,16,19,22,26,29,30,34,41,44];
const backslash = [1,1,1,1,0,0,1,0,1,1,1,1];
const dirs = [[0,1],[1,0],[0,-1],[-1,0]];
function trace(mask) {
  let y = 0, x = 0, d = 0, lit = 0;
  const seen = new Set();
  while (y>=0 && x>=0 && y<7 && x<7) {
    const pos = 7*y+x, key = 4*pos+d;
    if (seen.has(key)) return false;
    seen.add(key);
    if (pos === 18) lit |= 1;
    if (pos === 46) lit |= 2;
    const i = cells.indexOf(pos);
    if (i >= 0) d ^= (backslash[i] ^ ((mask>>i)&1)) ? 1 : 3;
    y += dirs[d][0];
    x += dirs[d][1];
  }
  return y === 6 && x === 7 && lit === 3;
}
let best = null;
for (let mask = 0; mask < 1<<12; ++mask) {
  const ids = cells.flatMap((_,i) => mask & (1<<i) ? [i+1] : []);
  if ((!best || ids.length < best.length) && trace(mask)) best = ids;
}
console.log(best ? [best.length,...best].join(" ") : "NO SOLUTION");
