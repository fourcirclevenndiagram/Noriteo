# Tcl: pass the board as a value to each recursive call.
proc search {b} {
    set i [lsearch -exact $b 0]
    if {$i < 0} {
        set rows {}
        for {set r 0} {$r < 4} {incr r} {
            lappend rows [join [lrange $b [expr {$r*4}] [expr {$r*4+3}]] ""]
        }
        puts [join $rows " "]
        return
    }
    set r [expr {$i/4}]
    set c [expr {$i%4}]
    for {set n 1} {$n <= 4} {incr n} {
        set ok 1
        for {set j 0} {$j < 4} {incr j} {
            set box [expr {($r/2*2+$j/2)*4+$c/2*2+$j%2}]
            if {[lindex $b [expr {$r*4+$j}]] == $n ||
                [lindex $b [expr {$j*4+$c}]] == $n ||
                [lindex $b $box] == $n} {set ok 0; break}
        }
        if {$ok} {
            set next $b
            lset next $i $n
            search $next
        }
    }
}
search {1 2 0 4 0 4 1 0 0 1 4 0 4 0 0 1}
