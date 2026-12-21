"use strict";
const minutes = [1,3,6,8,12,16], names = "ABCDEF";
const forbidden = new Set(["AD","BC","EF"]);
const memo = new Map();
function solve(far, back) {
  if (far === 63) return [0,1];
  const key = 2*far + Number(back);
  if (memo.has(key)) return memo.get(key);
  let best = Infinity, count = 0;
  function consider(group, duration) {
    const [rest, ways] = solve(far ^ group, !back);
    const cost = duration + rest;
    if (cost < best) {best = cost; count = ways;}
    else if (cost === best) count += ways;
  }
  for (let i=0; i<6; ++i) {
    if (Boolean(far & (1<<i)) !== back) continue;
    if (back) consider(1<<i, minutes[i]);
    else for (let j=i+1; j<6; ++j) {
      if (far & (1<<j) || forbidden.has(names[i]+names[j])) continue;
      consider((1<<i)|(1<<j), Math.max(minutes[i], minutes[j]));
    }
  }
  memo.set(key, [best,count]);
  return [best,count];
}
console.log(solve(0,false).join(" "));
