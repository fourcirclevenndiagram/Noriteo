# Lantern Bridge: 재귀 DP로 전진 두 명·복귀 한 명 규칙에서 최소 시간과 최적 경로 수를 찾는다.
set minutes {1 3 6 8 12 16}
# far는 건너편 6명 비트마스크, back은 복귀 여부다. 63일 때 전원 도착이므로 {0 1}을 반환한다.
proc solve {far back} {
    global minutes memo
    if {$far == 63} {return {0 1}}
    # 키 (far,back)별로 두 값의 리스트를 캐시해서 중복 계산을 줄인다.
    if {[info exists memo($far,$back)]} {return $memo($far,$back)}
    set best 100000
    set count 0
    for {set i 0} {$i<6} {incr i} {
        # 이동하는 쪽에 있는 사람 i만 선택한다. 복귀 시 i=j이고 전진 시 i<j로 다음 사람을 정한다.
        if {(($far >> $i) & 1) != $back} continue
        set first [expr {$back ? $i : $i+1}]
        set last [expr {$back ? $i : 5}]
        for {set j $first} {$j <= $last} {incr j} {
            if {!$back && ($far & (1 << $j))} continue
            # 비트 OR로 이동하는 집합을 만들고 금지 조합을 건너뛴다.
            set group [expr {(1 << $i) | (1 << $j)}]
            if {$group in {9 6 48}} continue
            # XOR로 집합 위치를 반전시키고 1-back으로 방향을 바꾼다. lassign으로 비용과 경우의 수를 두 변수에 나눈다.
            lassign [solve [expr {$far ^ $group}] [expr {1-$back}]] rest ways
            set cost [expr {$rest + [lindex $minutes $j]}]
            # 최소 비용과 방법 수를 갱신한다. 같은 비용은 경로 수를 더한다.
            if {$cost < $best} {
                set best $cost
                set count $ways
            } elseif {$cost == $best} {incr count $ways}
        }
    }
    # set 명령은 저장한 값을 반환하므로 캐시 기록과 반환을 한 줄로 한다.
    return [set memo($far,$back) [list $best $count]]
}
puts [solve 0 0]
