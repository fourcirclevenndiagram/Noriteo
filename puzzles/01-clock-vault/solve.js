"use strict";

// A depth-first backtracking search constructs only distinct-digit codes.
function* candidates(digits=[], used=new Set()) {
  if (digits.length===5) {
    const [a,b,c,d,e]=digits;
    if (a+b+c+d+e===23 && a===2*e && b===d+3 && c===a-d) {
      const code=Number(digits.join(""));
      if (code%17===0) yield code;
    }
    return;
  }
  for (let digit=0;digit<=9;digit++) {
    if ((digits.length===0 && digit===0) || used.has(digit)) continue;
    digits.push(digit);
    used.add(digit);
    yield* candidates(digits,used);
    used.delete(digit);
    digits.pop();
  }
}
for (const code of candidates()) console.log(code);
