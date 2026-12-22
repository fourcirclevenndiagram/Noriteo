# 얼음 금고: 벽 앞까지 미끄러지는 방향 선택의 횟수를 최소화해 보석 a~c를 모으고 목표 G에 도달하는 BFS이다.
set board [join {
    ######### #S..#..## ###...c## #....a#.# ##......#
    ##.b.#.## ##......# ##.#...G# #########
} ""]
# string first는 시작점의 0부터 세는 인덱스를 반환한다. 보드를 한 줄로 합쳤으므로 이동 간격은 1 또는 9이다.
set start [string first S $board]
# 리스트 안에 [위치, 수집 비트 마스크, 경로] 리스트를 넣어 큐로 사용한다. seen은 위치와 마스크를 묶은 연관 배열이다.
set queue [list [list $start 0 ""]]
set seen($start,0) 1
# head를 늘려 FIFO 순서를 유지하고 lassign으로 큐의 상태를 변수 세 개에 나눈다.
for {set head 0} {$head < [llength $queue]} {incr head} {
    lassign [lindex $queue $head] pos mask path
    # G에 정지하고 세 보석 비트가 모두 설정된 7일 때만 성공한다. BFS의 최초 성공은 최소 방향 선택 횟수다.
    if {[string index $board $pos] eq "G" && $mask == 7} {
        puts "[string length $path] $path"
        exit
    }
    # 두 리스트를 나란히 반복해 방향별 보드 인덱스 증분과 문자 이름을 대응한다.
    foreach step {1 9 -1 -9} move {R D L U} {
        set at $pos
        set bits $mask
        # 벽 앞까지 미끄러진다. string first는 a,b,c 중 하나면 0~2를 반환하며, 없는 문자는 -1이다. 위치별 비트를 OR한다.
        while {[string index $board [expr {$at+$step}]] ne "#"} {
            incr at $step
            set gem [string first [string index $board $at] abc]
            if {$gem >= 0} {set bits [expr {$bits | (1 << $gem)}]}
        }
        # info exists로 방문 배열의 키가 있는지 검사한다. 처음 발견한 정지 위치/보석 상태만 큐에 추가한다.
        if {![info exists seen($at,$bits)]} {
            set seen($at,$bits) 1
            lappend queue [list $at $bits $path$move]
        }
    }
}
puts "NO SOLUTION"
