// Clockwork: 가능한 시간을 완전 탐색하며 정확히 한 시계의 표시값만 불일치하는 경우를 찾는다.
"use strict";
// 각 쌍은 [주기, 표시값]이다. 예를 들어 정상 값은 경과 시간 % 주기다.
const clocks = [[5,4], [7,6], [9,1], [11,8], [13,9]];
for (let t = 1; t <= 5000; ++t) {
  // flatMap은 시계별로 정상일 때 빈 배열, 틀릴 때 이름 하나를 반환한 후 합친다.
  const faulty = clocks.flatMap(([period,reading], i) =>
    t % period === reading ? [] : [String.fromCharCode(65+i)]);
  // 길이가 1인 경우만 정답 후보로 출력한다. 문자 코드 65는 A다.
  if (faulty.length === 1) console.log(t, faulty[0]);
}
