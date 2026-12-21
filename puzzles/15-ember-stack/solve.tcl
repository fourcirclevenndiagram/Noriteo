# Iterative deepening. A flip can repair at most one broken boundary.
proc search {s remaining last path} {
    set breaks 0
    foreach a $s b [linsert [lrange $s 1 end] end 7] {
        if {$b != $a + 1} {incr breaks}
    }
    if {!$breaks} {return $path}
    if {$breaks > $remaining} {return ""}
    for {set k 2} {$k <= 6} {incr k} {
        if {$last == $k} continue
        set next {}
        for {set i [expr {$k-1}]} {$i >= 0} {incr i -1} {
            lappend next [expr {-[lindex $s $i]}]
        }
        lappend next {*}[lrange $s $k end]
        set answer [search $next [expr {$remaining-1}] $k $path$k]
        if {$answer ne ""} {return $answer}
    }
    return ""
}
set start {-2 3 -5 6 4 -1}
for {set limit 1} {1} {incr limit} {
    set answer [search $start $limit 0 ""]
    if {$answer ne ""} {puts "[string length $answer] $answer"; break}
}
