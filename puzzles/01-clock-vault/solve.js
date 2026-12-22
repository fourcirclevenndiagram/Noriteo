// [시계 금고] 재귀 백트래킹으로 서로 다른 숫자 다섯 개의 순열을 구성하는 풀이.
"use strict";

// A depth-first backtracking search constructs only distinct-digit codes.
// function*은 제너레이터 선언이다. digits는 현재 선택 순서, Set은 사용한 숫자의 집합이다.
function* candidates(digits=[], used=new Set()) {
  // 깊이가 5에 도달하면 후보가 완성되었으므로 단서들을 한꺼번에 검사한다.
  if (digits.length===5) {
    // 배열 구조 분해 할당으로 다섯 자리를 각각 변수 a~e에 대응시킨다.
    const [a,b,c,d,e]=digits;
    if (a+b+c+d+e===23 && a===2*e && b===d+3 && c===a-d) {
      // join("")으로 문자열을 만들고 Number로 정수 변환한다. yield는 조건을 만족한 해를 호출자에게 하나씩 전달한다.
      const code=Number(digits.join(""));
      if (code%17===0) yield code;
    }
    return;
  }
  // 첫 숫자가 0이거나 이미 사용 중인 숫자는 가지치기한다.
  for (let digit=0;digit<=9;digit++) {
    if ((digits.length===0 && digit===0) || used.has(digit)) continue;
    // 배열과 집합에 숫자를 추가하고 yield*로 하위 재귀가 생성한 해를 그대로 전달한다.
    digits.push(digit);
    used.add(digit);
    yield* candidates(digits,used);
    // 백트래킹의 핵심: 재귀 호출이 끝나면 집합과 배열의 마지막 선택을 모두 원상 복구한다.
    used.delete(digit);
    digits.pop();
  }
}
// for...of는 제너레이터가 yield한 해를 차례대로 받아 출력한다.
for (const code of candidates()) console.log(code);
