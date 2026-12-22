// Lantern Bridge: 랜턴을 가진 쪽과 건너편 사람 집합을 상태로 둔 메모이제이션 DP이다.
"use strict";
// 각 A~F의 이동 시간이 오름차순으로 정리되어 있다. 금지 쌍은 Set에 보관한다.
const minutes = [1,3,6,8,12,16], names = "ABCDEF";
const forbidden = new Set(["AD","BC","EF"]);
const memo = new Map();
// far는 건너편 사람 6비트, back은 복귀 여부다. 결과는 [최소 시간, 최소 시간으로 도달하는 방법 수]이다.
function solve(far, back) {
  if (far === 63) return [0,1];
  // far*2+back으로 두 정보를 하나의 키로 합친다. 같은 상태의 해는 Map에서 재사용한다.
  const key = 2*far + Number(back);
  if (memo.has(key)) return memo.get(key);
  let best = Infinity, count = 0;
  // 가능한 이동마다 XOR로 사람 위치를 반전하고 !back으로 방향을 전환하여 남은 최적해를 구한다.
  function consider(group, duration) {
    const [rest, ways] = solve(far ^ group, !back);
    const cost = duration + rest;
    // 더 짧은 경로 발견 시 시간/방법 수를 바꾸고, 같은 시간일 때는 방법 수만 더한다.
    if (cost < best) {best = cost; count = ways;}
    else if (cost === best) count += ways;
  }
  for (let i=0; i<6; ++i) {
    // 복귀면 건너편의 한 명, 전진이면 이쪽에 있는 두 명을 선택한다. i<j와 금지 쌍으로 중복/위반을 피한다.
    if (Boolean(far & (1<<i)) !== back) continue;
    if (back) consider(1<<i, minutes[i]);
    else for (let j=i+1; j<6; ++j) {
      if (far & (1<<j) || forbidden.has(names[i]+names[j])) continue;
      consider((1<<i)|(1<<j), Math.max(minutes[i], minutes[j]));
    }
  }
  // 모든 이동 후보를 비교한 최적 결과를 캐시에 기록한다.
  memo.set(key, [best,count]);
  return [best,count];
}
console.log(solve(0,false).join(" "));
