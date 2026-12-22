// Ember Stack: 접두 구간 역순 + 부호 반전 연산으로 목표 배열에 도달하는 최소 경로를 BFS로 찾는다.
"use strict";
// 배열은 블록 순서와 방향을 함께 나타내고 join() 문자열은 비교 및 방문 키로 쓰인다.
const start = [-2, 3, -5, 6, 4, -1];
const target = "1,2,3,4,5,6";
function shortest() {
  // 큐의 각 원소는 [배열 상태, 지금까지의 뒤집기 길이 문자열]이다.
  const queue = [[start, ""]];
  const seen = new Set([start.join()]);
  // shift() 대신 인덱스를 증가시키면 배열 앞부분을 매번 당기지 않아도 된다.
  for (let head = 0; head < queue.length; ++head) {
    const [state, path] = queue[head];
    // 최초로 목표를 만난 경로가 최소 연산 횟수다. k는 한 자리 숫자이므로 문자열 길이가 횟수다.
    if (state.join() === target) return path.length + " " + path;
    for (let k = 2; k <= state.length; k++) {
      // slice()가 새 배열을 만들고 reverse(), map()으로 역순과 부호를 처리한다. 원래 상태는 유지한다.
      const flipped = state.slice(0,k).reverse().map(v => -v);
      const next = flipped.concat(state.slice(k));
      // Set에 등록된 동일 상태는 건너뛰어 불필요한 재탐색을 막는다.
      if (seen.has(next.join())) continue;
      seen.add(next.join());
      queue.push([next, path + k]);
    }
  }
  return "NO SOLUTION";
}
console.log(shortest());
