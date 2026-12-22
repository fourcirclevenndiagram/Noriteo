'use strict';
// 따옴표, 알파벳, 숫자가 한 글자도 없는 등호 오른쪽을 읽어 보자.
const spell =
  (!![]+[])[+!+[]] +
  (![]+[])[+!+[]] +
  ({}+[])[!+[]+!+[]+!+[]+!+[]+!+[]] +
  (![]+[])[!+[]+!+[]+!+[]+!+[]];

// 같은 규칙을 단계별로 펼쳐 본다. 빈 배열도 조건식에서는 참이다.
// +[] 는 빈 문자열을 숫자 0으로 바꾼다. !+[] 는 true, +!+[] 는 1이다.
const sources = [
  { form: '(!![]+[])', text: !![] + [] },
  { form: '(![]+[])',  text: ![] + [] },
  { form: '({}+[])',   text: {} + [] },
  { form: '([][[]]+[])', text: [][[]] + [] },  // 빈 배열의 빈 문자열 키는 undefined
];
const simple = 'race';
if (spell !== simple) throw Error('해독 실패');
console.log('주문 결과', spell);
console.table(sources);

// 첫 출현 위치로 색인을 만든다. 생성한 식은 글자로만 출력한다.
const dict = new Map();
for (const { form, text } of sources) {
  Array.from(text).forEach((letter, i) => {
    if (dict.has(letter) || !/^[a-z]$/.test(letter)) return;
    // true 하나로 배열을 조회하면 키가 "true"가 되므로 한 자리 1에는 +가 더 필요하다.
    const index = i === 0 ? '+[]' : i === 1 ? '+!+[]' : Array(i).fill('!+[]').join('+');
    dict.set(letter, `${form}[${index}]`);
  });
}
const word = process.argv[2] ?? 'fruit';
if (!word || !Array.from(word).every(ch => dict.has(ch))) {
  console.error('가능한 글자', [...dict.keys()].sort().join(' '));
  process.exitCode = 1;
} else {
  console.log(`직접 해독해 보기 · ${word}`);
  console.log(Array.from(word, ch => dict.get(ch)).join(' +\n'));
}
