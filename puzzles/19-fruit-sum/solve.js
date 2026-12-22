// Fruit Sum: 자릿수와 나머지 제약을 활용해 LIME + KIWI = MELON의 숫자 치환을 찾는다.
"use strict";
// Derive the final two letters from the column sums.
// 네 자리 수 두 개의 5자리 합은 앞자리가 1이다.
const m = 1;
// 앞자리 L,K는 2 이상이고 K<L인 조합만 선택한다.
for (let l=2; l<=9; ++l)
  for (let k=2; k<l; ++k)
    for (let i=0; i<=9; ++i)
      for (let w=0; w<=9; ++w) {
        // 자릿값 전개로 KIWI 값을 계산하고 4의 배수인 경우에만 계속한다.
        const kiwi = 1000*k + 101*i + 10*w;
        if (kiwi % 4 !== 0) continue;
        for (let e=0; e<=9; ++e) {
          const lime = 1000*l + 100*i + 10*m + e;
          // MELON의 상위 세 자리 MEL이 일치하는지 Math.floor를 이용해 비교한다.
          const sum = lime + kiwi;
          if (Math.floor(sum/100) !== 100*m + 10*e + l) continue;
          // 끝의 두 자리를 추출한다. 모든 문자의 값을 Set으로 만들었을 때 크기가 8이면 중복이 없다.
          const o = Math.floor(sum/10)%10, n = sum%10;
          if (new Set([l,i,m,e,k,w,o,n]).size === 8)
            console.log(lime, "+", kiwi, "=", sum);
        }
      }
