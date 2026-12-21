# Run with jq -nr -f solve.jq
[[5,4],[7,6],[9,1],[11,8],[13,9]] as $clocks
| range(1;5001) as $t
| [range(0;5) as $i
   | $clocks[$i] as $c
   | select(($t % $c[0]) != $c[1])
   | "ABCDE"[$i:$i+1]]
| select(length == 1)
| "\($t) \(.[0])"
