"use strict";
const clocks = [[5,4], [7,6], [9,1], [11,8], [13,9]];
for (let t = 1; t <= 5000; ++t) {
  const faulty = clocks.flatMap(([period,reading], i) =>
    t % period === reading ? [] : [String.fromCharCode(65+i)]);
  if (faulty.length === 1) console.log(t, faulty[0]);
}
