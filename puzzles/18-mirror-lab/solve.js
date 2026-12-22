// Mirror Lab: 12개 거울의 뒤집기 조합을 조사해 두 수정에 빛이 닿고 지정 출구로 나가는 최소 변경을 찾는다.
"use strict";
// Mirrors are numbered in row-major order. Store their linear indices.
// 7×7 격자 좌표를 7*y+x로 일렬 인덱스화하고 거울 기울기를 0/1로 저장한다.
const cells = [6,7,8,16,19,22,26,29,30,34,41,44];
const backslash = [1,1,1,1,0,0,1,0,1,1,1,1];
const dirs = [[0,1],[1,0],[0,-1],[-1,0]];
// mask의 i번째 비트는 i번 거울을 뒤집을지 결정한다. 방향은 0=오른쪽, 1=아래, 2=왼쪽, 3=위다.
function trace(mask) {
  let y = 0, x = 0, d = 0, lit = 0;
  const seen = new Set();
  while (y>=0 && x>=0 && y<7 && x<7) {
    // 위치와 방향을 합친 키가 같은 시뮬레이션 상태를 뜻한다. 재방문하면 빛이 순환하므로 실패다.
    const pos = 7*y+x, key = 4*pos+d;
    if (seen.has(key)) return false;
    seen.add(key);
    // 두 수정의 점등을 각각 bit 0, bit 1로 기록한다.
    if (pos === 18) lit |= 1;
    if (pos === 46) lit |= 2;
    const i = cells.indexOf(pos);
    // 현재 기울기 XOR 뒤집기 비트로 실제 기울기를 구하고 방향을 XOR 1 또는 3으로 반사한다.
    if (i >= 0) d ^= (backslash[i] ^ ((mask>>i)&1)) ? 1 : 3;
    y += dirs[d][0];
    x += dirs[d][1];
  }
  // 격자를 나간 좌표가 목표 출구이며 두 수정의 비트가 모두 켜져야 성공이다.
  return y === 6 && x === 7 && lit === 3;
}
let best = null;
// 2^12개 조합을 돌며 이미 발견한 정답보다 거울 수가 적을 때만 시뮬레이션한다.
for (let mask = 0; mask < 1<<12; ++mask) {
  const ids = cells.flatMap((_,i) => mask & (1<<i) ? [i+1] : []);
  if ((!best || ids.length < best.length) && trace(mask)) best = ids;
}
console.log(best ? [best.length,...best].join(" ") : "NO SOLUTION");
