"use strict";
const start = [-2, 3, -5, 6, 4, -1];
const target = "1,2,3,4,5,6";
function shortest() {
  const queue = [[start, ""]];
  const seen = new Set([start.join()]);
  for (let head = 0; head < queue.length; ++head) {
    const [state, path] = queue[head];
    if (state.join() === target) return path.length + " " + path;
    for (let k = 2; k <= state.length; k++) {
      const flipped = state.slice(0,k).reverse().map(v => -v);
      const next = flipped.concat(state.slice(k));
      if (seen.has(next.join())) continue;
      seen.add(next.join());
      queue.push([next, path + k]);
    }
  }
  return "NO SOLUTION";
}
console.log(shortest());
