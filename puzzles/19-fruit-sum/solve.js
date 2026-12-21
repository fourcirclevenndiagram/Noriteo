"use strict";
// Derive the final two letters from the column sums.
const m = 1;
for (let l=2; l<=9; ++l)
  for (let k=2; k<l; ++k)
    for (let i=0; i<=9; ++i)
      for (let w=0; w<=9; ++w) {
        const kiwi = 1000*k + 101*i + 10*w;
        if (kiwi % 4 !== 0) continue;
        for (let e=0; e<=9; ++e) {
          const lime = 1000*l + 100*i + 10*m + e;
          const sum = lime + kiwi;
          if (Math.floor(sum/100) !== 100*m + 10*e + l) continue;
          const o = Math.floor(sum/10)%10, n = sum%10;
          if (new Set([l,i,m,e,k,w,o,n]).size === 8)
            console.log(lime, "+", kiwi, "=", sum);
        }
      }
