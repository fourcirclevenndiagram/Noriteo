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
const directions = [[-1,0,"U"],[0,1,"R"],[1,0,"D"],[0,-1,"L"]];

function solve(grid) {
  const r0 = grid.findIndex(row => row.includes("S"));
  const c0 = grid[r0].indexOf("S");
  const queue = [[r0,c0,""]];
  const seen = new Set([`${r0},${c0}`]);
  // The queue is FIFO; the first arrival at G is shortest.
  for (let head = 0; head < queue.length; ++head) {
    const [r,c,path] = queue[head];
    if (grid[r][c] === "G") return path;
    for (const [dr,dc,d] of directions) {
      const y = r+dr, x = c+dc, key = `${y},${x}`;
      if (grid[y]?.[x] === undefined || grid[y][x] === "#" || seen.has(key)) continue;
      seen.add(key);
      queue.push([y,x,path+d]);
    }
  }
  return null;
}
const path = solve(maze);
console.log(path === null ? "NO PATH" : `${path.length} ${path}`);
