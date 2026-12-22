// [미로] BFS로 S에서 G까지의 최단 이동 문자열을 찾는다. 각 큐 항목에 완성되지 않은 경로를 포함한다.
"use strict";
const maze = [
  "###########",
  "#S..#....G#",
  "#.#.#.###.#",
  "#.#...#...#",
  "#.###.#.#.#",
  "#.....#.#.#",
  "###.###.#.#",
  "#.........#",
  "###########",
];
// 각 원소는 [행 변화량, 열 변화량, 이동 문자]이며 상하좌우만 이동한다.
const directions = [[-1,0,"U"],[0,1,"R"],[1,0,"D"],[0,-1,"L"]];

function solve(grid) {
  // findIndex는 조건을 만족하는 첫 행의 인덱스, indexOf는 S가 들어 있는 열의 인덱스를 반환한다.
  const r0 = grid.findIndex(row => row.includes("S"));
  const c0 = grid[r0].indexOf("S");
  // 큐 항목은 [행, 열, 경로]이고, Set은 좌표를 문자열 키로 저장해 중복 방문을 막는다.
  const queue = [[r0,c0,""]];
  const seen = new Set([`${r0},${c0}`]);
  // The queue is FIFO; the first arrival at G is shortest.
  // shift()로 배열 앞을 계속 삭제하는 대신 head만 증가시키므로 큐 뒤쪽 원소를 매번 밀지 않아도 된다.
  for (let head = 0; head < queue.length; ++head) {
    const [r,c,path] = queue[head];
    if (grid[r][c] === "G") return path;
    // 배열 구조 분해로 각 방향의 변화량과 문자열을 얻고 이웃 좌표를 계산한다.
    for (const [dr,dc,d] of directions) {
      const y = r+dr, x = c+dc, key = `${y},${x}`;
      // 옵셔널 체이닝(?.)으로 행이 없는 경우에도 안전하게 검사한다. 범위 밖, 벽, 방문한 이웃은 건너뛴다.
      if (grid[y]?.[x] === undefined || grid[y][x] === "#" || seen.has(key)) continue;
      // 발견하면 즉시 seen에 기록하고 기존 경로에 방향 문자를 덧붙여 큐 뒤에 저장한다.
      seen.add(key);
      queue.push([y,x,path+d]);
    }
  }
  return null;
}
const path = solve(maze);
// 경로가 없으면 NO PATH, 있으면 이동 횟수와 이동 문자열을 출력한다.
console.log(path === null ? "NO PATH" : `${path.length} ${path}`);
