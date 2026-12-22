# Ember Stack: 깊이 제한을 늘리며 최소 접두 뒤집기 경로를 찾는 반복 심화 탐색이다.
# Iterative deepening. A flip can repair at most one broken boundary.
# s는 리스트 상태, remaining은 남은 깊이, last는 직전 길이, path는 기록이다.
proc search {s remaining last path} {
    set breaks 0
    # foreach에 두 리스트를 전달해 현재 블록과 다음 블록을 나란히 읽고, 끝의 가상 7도 검사한다.
    foreach a $s b [linsert [lrange $s 1 end] end 7] {
        if {$b != $a + 1} {incr breaks}
    }
    # 모든 경계가 맞으면 성공이다. 한 뒤집기로 최대 하나의 경계가 개선되므로 남은 깊이보다 많으면 가지치기한다.
    if {!$breaks} {return $path}
    if {$breaks > $remaining} {return ""}
    for {set k 2} {$k <= 6} {incr k} {
        # 같은 길이로 연속 뒤집으면 취소되므로 제외한다.
        if {$last == $k} continue
        # 뒤에서 앞으로 읽어 음수 부호를 붙이고 lappend로 새 리스트를 만든다.
        set next {}
        for {set i [expr {$k-1}]} {$i >= 0} {incr i -1} {
            lappend next [expr {-[lindex $s $i]}]
        }
        # {*}는 리스트를 여러 인자로 펼쳐 접두 구간 바깥 원소를 그대로 추가한다.
        lappend next {*}[lrange $s $k end]
        # 재귀 호출의 문자열이 비어 있지 않으면 성공한 경로를 바로 반환한다.
        set answer [search $next [expr {$remaining-1}] $k $path$k]
        if {$answer ne ""} {return $answer}
    }
    return ""
}
set start {-2 3 -5 6 4 -1}
# 첫 성공이 최소 연산이 되도록 깊이 한도를 1부터 늘린다.
for {set limit 1} {1} {incr limit} {
    set answer [search $start $limit 0 ""]
    if {$answer ne ""} {puts "[string length $answer] $answer"; break}
}
