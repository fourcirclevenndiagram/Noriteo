# Fruit Sum: jq의 range와 select로 서로 다른 숫자 치환 조건을 만족하는 덧셈을 탐색한다.
# A five-digit sum of two four-digit terms forces M=1.
# 4자리 두 수를 더해 5자리가 되면 M=1이다. as는 현재 값을 변수로 기억한다.
1 as $m
# L과 K는 2 이상이며 K<L인 범위만 생성한다. range의 상한은 포함하지 않는다.
| range(2;10) as $l
| range(2;$l) as $k
| range(0;10) as $i
| range(0;10) as $w
# 각 문자를 자릿값으로 계산하고 KIWI가 4의 배수인 경우만 남긴다.
| ($k*1000 + $i*101 + $w*10) as $kiwi
| select($kiwi % 4 == 0)
| range(0;10) as $e
| ($l*1000 + $i*100 + $m*10 + $e) as $lime
| ($lime + $kiwi) as $s
# floor로 합의 마지막 두 자리를 버려 MEL 부분을 검사한다.
| select(($s/100|floor) == $m*100 + $e*10 + $l)
# O와 N은 합에서 십의 자리와 일의 자리를 추출한다.
| (($s/10|floor) % 10) as $o
| ($s % 10) as $n
# unique로 중복 숫자를 제거한 결과 길이가 8이어야 모든 문자가 다른 숫자다.
| select(([$l,$i,$m,$e,$k,$w,$o,$n] | unique | length) == 8)
| "\($lime) + \($kiwi) = \($s)"
