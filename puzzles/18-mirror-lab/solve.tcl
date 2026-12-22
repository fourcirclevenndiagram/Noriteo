# Mirror Lab: Tcl 리스트와 연관 배열로 광선 경로 및 12비트 거울 반전 조합을 검사한다.
set cells {6 7 8 16 19 22 26 29 30 34 41 44}
set back {1 1 1 1 0 0 1 0 1 1 1 1}
# mask는 반전 집합이다. global로 프로시저 바깥의 거울 위치와 초기 방향 리스트를 참조한다.
proc trace {mask} {
    global cells back
    set r 0; set c 0; set d 0; set lit 0
    while {$r>=0 && $c>=0 && $r<7 && $c<7} {
        # 7×7 격자를 일차원 위치로 바꾼다. seen(위치,방향) 키를 다시 만나면 순환이다.
        set pos [expr {7*$r+$c}]
        if {[info exists seen($pos,$d)]} {return 0}
        set seen($pos,$d) 1
        # 빛이 수정에 닿을 때 각 비트를 켠다. 둘 다 점등된 lit 값은 3이다.
        if {$pos==18} {set lit [expr {$lit|1}]}
        if {$pos==46} {set lit [expr {$lit|2}]}
        # 현재 칸에 거울이 있는지 찾는다. -exact는 정확한 원소 비교이며 실패하면 -1이다.
        set i [lsearch -exact $cells $pos]
        if {$i>=0} {
            # 초기 기울기에 mask의 비트를 XOR하고 방향을 반사한다.
            set slope [expr {[lindex $back $i] ^ (($mask>>$i)&1)}]
            set d [expr {$d ^ ($slope ? 1 : 3)}]
        }
        incr r [lindex {0 1 0 -1} $d]
        incr c [lindex {1 0 -1 0} $d]
    }
    return [expr {$r==6 && $c==7 && $lit==3}]
}
# 12개 거울의 뒤집기 조합 4096개를 검토한다. 최적 개수의 초기값을 가능한 최대보다 크게 잡는다.
set fewest 13
for {set mask 0} {$mask<4096} {incr mask} {
    set ids {}
    for {set i 0} {$i<12} {incr i} {
        if {$mask & (1<<$i)} {lappend ids [expr {$i+1}]}
    }
    # 반전 개수가 더 적고 trace 결과가 참이면 더 좋은 답으로 기록한다.
    if {[llength $ids] < $fewest && [trace $mask]} {
        set best $ids
        set fewest [llength $ids]
    }
}
if {$fewest==13} {puts "NO SOLUTION"} else {puts [linsert $best 0 $fewest]}
