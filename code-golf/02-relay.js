'use strict';
// 1번부터 원을 돌며 매 k번째 구슬을 빼면 어느 번호가 남을까?
// const g= 부터 세미콜론까지 한 줄 전체를 채점한다.
const g=(n,k)=>n<2?1:(g(n-1,k)+k-1)%n+1;

function reference(n, k) {
  // 읽기 쉬운 방식은 실제로 배열에서 하나씩 꺼내는 것.
  const ring = Array.from({ length: n }, (_, i) => i + 1);
  const removed = [];
  let cursor = 0;
  while (ring.length > 1) {
    // 현재 구슬을 1로 세므로 k - 1칸만 움직인다.
    cursor = (cursor + k - 1) % ring.length;
    removed.push(ring.splice(cursor, 1)[0]);
    // 방금 빈자리를 채운 다음 구슬부터 새로 센다.
  }
  return { removed, winner: ring[0] };
}

function check() {
  let total = 0;
  for (let n = 1; n <= 100; n++) {
    for (let k = 1; k <= 50; k++) {
      const want = reference(n, k).winner;
      const got = g(n, k);
      if (got !== want) throw Error(`n=${n}, k=${k}  기대 ${want}  실제 ${got}`);
      total++;
    }
  }
  const lines = require('fs').readFileSync(__filename, 'utf8').split(/\r?\n/);
  const answers = lines.filter(s => s.startsWith('const g='));
  if (answers.length !== 1) throw Error('const g= 로 시작하는 한 줄이 필요합니다.');
  const bytes = Buffer.byteLength(answers[0]);
  console.log(`${total}개 통과 · ${bytes} / 42 바이트`);
  if (bytes > 42) process.exitCode = 1;
}

if (process.argv[2] === '--check') {
  check();
} else {
  const n = Number(process.argv[2] ?? 7), k = Number(process.argv[3] ?? 3);
  if (![n, k].every(x => Number.isInteger(x) && x >= 1 && x <= 500)) {
    console.error('구슬 수와 간격은 1~500 사이의 정수로 넣으세요.');
    process.exitCode = 1;
  } else {
    console.log('탈락 순서', reference(n, k).removed.join(' → ') || '없음');
    console.log('마지막 구슬', g(n, k));
  }
}
