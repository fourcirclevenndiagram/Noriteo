"use strict";

function matches(order) {
  const [a,b,c,d,e,f]=[..."ABCDEF"].map(c=>order.indexOf(c));
  return c===a+2 && b<e && d+1===f && a!==0 && b<d && e<c && f>c;
}

function* rankings(prefix, remaining) {
  if (remaining.length===0) {
    if (matches(prefix)) yield prefix;
    return;
  }
  for (let i=0;i<remaining.length;i++) {
    const label=remaining[i];
    // A cannot finish first, so prune it before recursion.
    if (prefix.length===0 && label==="A") continue;
    yield* rankings(prefix+label,remaining.slice(0,i)+remaining.slice(i+1));
  }
}
for (const order of rankings("","ABCDEF")) console.log(order);
