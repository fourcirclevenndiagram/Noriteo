"use strict";
const regions = [
    "DDDEEHHH", "DDDEEHHH", "GGGAHHHH", "GGAAAHFF",
    "GAAAAFFF", "AAAAAFFB", "AAACCCBB", "ACCCCCCB"
];
// One recursive level per row. The diagonal indices are r+c and r-c.
function search(row, cols, up, down, areas, path) {
  if (row === 8) {
    console.log(path);
    return;
  }
  for (let c=0; c<8; ++c) {
    const bit = 1<<c, u = 1<<(row+c), d = 1<<(row-c+7);
    const area = 1<<(regions[row].charCodeAt(c)-65);
    if ((cols&bit) || (up&u) || (down&d) || (areas&area)) continue;
    search(row+1, cols|bit, up|u, down|d, areas|area, path+(c+1));
  }
}
search(0,0,0,0,0,"");
