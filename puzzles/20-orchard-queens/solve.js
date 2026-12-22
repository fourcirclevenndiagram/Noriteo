// Orchard Queens: 8개 영역 각각에 하나씩, 서로 공격하지 않는 퀸의 배치를 비트마스크 DFS로 찾는다.
"use strict";
// 1글자 A~H가 칸의 영역을 표시한다.
const regions = [
    "DDDEEHHH", "DDDEEHHH", "GGGAHHHH", "GGAAAHFF",
    "GAAAAFFF", "AAAAAFFB", "AAACCCBB", "ACCCCCCB"
];
// One recursive level per row. The diagonal indices are r+c and r-c.
// row는 현재 행, cols/up/down/areas는 사용한 자리 제약을 표현하는 비트마스크다.
function search(row, cols, up, down, areas, path) {
  // 한 행씩 진행했으므로 여덟 번째 행까지 채우면 완성 경로를 출력한다.
  if (row === 8) {
    console.log(path);
    return;
  }
  for (let c=0; c<8; ++c) {
    // 열 및 대각선 번호를 1<<번호로 비트화한다. r-c의 음수 방지를 위해 7을 더한다.
    const bit = 1<<c, u = 1<<(row+c), d = 1<<(row-c+7);
    // charCodeAt에서 A의 문자 코드 65를 빼면 영역 번호 0~7이 된다.
    const area = 1<<(regions[row].charCodeAt(c)-65);
    if ((cols&bit) || (up&u) || (down&d) || (areas&area)) continue;
    // OR로 비트마스크를 확장해서 재귀 호출한다. 숫자와 문자열은 기존 상태를 직접 바꾸지 않는다.
    search(row+1, cols|bit, up|u, down|d, areas|area, path+(c+1));
  }
}
search(0,0,0,0,0,"");
