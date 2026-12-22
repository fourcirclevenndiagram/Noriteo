// [마블 도착 순위] 재귀 제너레이터로 A~F의 가능한 순서를 만들고 단서를 만족하는 순열을 반환한다.
"use strict";

function matches(order) {
  // 문자열을 전개하고 각 문자에 indexOf를 적용하여 선수별 0 기반 순위를 배열로 변환한다.
  const [a,b,c,d,e,f]=[..."ABCDEF"].map(c=>order.indexOf(c));
  // C는 A보다 두 자리 뒤, F는 D 바로 다음, A는 첫 순위가 아니라는 관계를 비롯한 단서를 모두 확인한다.
  return c===a+2 && b<e && d+1===f && a!==0 && b<d && e<c && f>c;
}

// prefix는 지금까지 정한 순서이고 remaining은 아직 배치하지 않은 선수들의 문자열이다.
function* rankings(prefix, remaining) {
  // 남은 선수가 없을 때만 완성된 순서를 검사하고 맞으면 yield로 전달한다.
  if (remaining.length===0) {
    if (matches(prefix)) yield prefix;
    return;
  }
  for (let i=0;i<remaining.length;i++) {
    const label=remaining[i];
    // A cannot finish first, so prune it before recursion.
    if (prefix.length===0 && label==="A") continue;
    // slice로 고른 문자만 제외한 나머지를 새로 만들며, yield*로 하위 제너레이터의 결과를 전달한다. 원본 문자열은 불변이라 복구 없이 다음 가지를 탐색할 수 있다.
    yield* rankings(prefix+label,remaining.slice(0,i)+remaining.slice(i+1));
  }
}
// for...of로 생성된 모든 유효한 순위를 하나씩 출력한다.
for (const order of rankings("","ABCDEF")) console.log(order);
