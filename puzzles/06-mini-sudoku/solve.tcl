# Tcl: pass the board as a value to each recursive call.
# [미니 스도쿠] 리스트 값으로 보드를 전달하며 재귀적으로 빈 칸을 채우는 Tcl 풀이.
proc search {b} {
    # lsearch -exact는 정확히 같은 원소의 첫 인덱스를 반환한다. 0은 빈 칸이고 -1은 일치하는 칸이 없다는 뜻이다.
    set i [lsearch -exact $b 0]
    # 빈 칸이 없으면 lrange로 네 칸씩 행을 잘라 join으로 연결해 완성된 해를 출력한다.
    if {$i < 0} {
        set rows {}
        for {set r 0} {$r < 4} {incr r} {
            lappend rows [join [lrange $b [expr {$r*4}] [expr {$r*4+3}]] ""]
        }
        puts [join $rows " "]
        return
    }
    # expr은 산술식을 평가한다. 정수끼리의 나눗셈은 몫을 돌려주고 %는 나머지를 계산한다.
    set r [expr {$i/4}]
    set c [expr {$i%4}]
    # 1~4를 차례대로 시도한다. Tcl for 문은 초기화, 조건식, 증가식, 실행 블록의 순서로 구성한다.
    for {set n 1} {$n <= 4} {incr n} {
        set ok 1
        for {set j 0} {$j < 4} {incr j} {
            # 같은 2×2 구역의 시작 좌표를 계산한 뒤 구역 내부의 j번째 칸 번호를 만든다.
            set box [expr {($r/2*2+$j/2)*4+$c/2*2+$j%2}]
            # lindex로 행·열·구역에서 후보 숫자가 있는지 확인한다. 중복이 하나라도 있으면 break로 검사 루프를 끝낸다.
            if {[lindex $b [expr {$r*4+$j}]] == $n ||
                [lindex $b [expr {$j*4+$c}]] == $n ||
                [lindex $b $box] == $n} {set ok 0; break}
        }
        # 후보가 유효하면 현재 보드를 next 변수에 복사하고 lset으로 해당 위치만 바꿔 다음 호출에 넘긴다.
        if {$ok} {
            set next $b
            lset next $i $n
            # Tcl의 값 복사 방식 덕분에 다른 후보를 검사할 때 원래 b를 직접 복구할 필요가 없다.
            search $next
        }
    }
}
search {1 2 0 4 0 4 1 0 0 1 4 0 4 0 0 1}
