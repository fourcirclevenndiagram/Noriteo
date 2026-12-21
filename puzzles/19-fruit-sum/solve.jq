# A five-digit sum of two four-digit terms forces M=1.
1 as $m
| range(2;10) as $l
| range(2;$l) as $k
| range(0;10) as $i
| range(0;10) as $w
| ($k*1000 + $i*101 + $w*10) as $kiwi
| select($kiwi % 4 == 0)
| range(0;10) as $e
| ($l*1000 + $i*100 + $m*10 + $e) as $lime
| ($lime + $kiwi) as $s
| select(($s/100|floor) == $m*100 + $e*10 + $l)
| (($s/10|floor) % 10) as $o
| ($s % 10) as $n
| select(([$l,$i,$m,$e,$k,$w,$o,$n] | unique | length) == 8)
| "\($lime) + \($kiwi) = \($s)"
