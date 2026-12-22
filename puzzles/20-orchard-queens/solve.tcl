# Orchard Queens: Tcl 연관 배열로 사용한 열·대각선·영역을 추적하며 퀸 배치를 검색한다.
# 8개 행의 영역 문자열을 리스트로 관리한다.
set regions {
    DDDEEHHH DDDEEHHH GGGAHHHH GGAAAHFF
    GAAAAFFF AAAAAFFB AAACCCBB ACCCCCCB
}
# 한 번 호출할 때 한 행에 퀸을 놓는다. global로 제약 배열을 모든 깊이에서 함께 접근한다.
proc search {r path} {
    global regions col up down area
    # 0~7행이 모두 채워졌으면 선택한 열 번호 문자열을 출력한다.
    if {$r == 8} {puts $path; return}
    for {set c 0} {$c<8} {incr c} {
        # lindex로 행을 읽고 string index로 영역 문자를 읽는다. r+c와 r-c는 대각선이다.
        set group [string index [lindex $regions $r] $c]
        set u [expr {$r+$c}]
        set d [expr {$r-$c}]
        # 제약 배열에 키가 존재한다면 해당 열, 대각선 또는 영역이 이미 점유되었다.
        if {[info exists col($c)] || [info exists up($u)] ||
            [info exists down($d)] || [info exists area($group)]} continue
        # 사용 표시 후 재귀 호출한다. 완료 후 unset으로 키를 지워 다음 후보를 시험한다.
        set col($c) 1; set up($u) 1; set down($d) 1; set area($group) 1
        search [expr {$r+1}] $path[expr {$c+1}]
        unset col($c) up($u) down($d) area($group)
    }
}
search 0 ""
