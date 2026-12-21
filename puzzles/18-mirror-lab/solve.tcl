set cells {6 7 8 16 19 22 26 29 30 34 41 44}
set back {1 1 1 1 0 0 1 0 1 1 1 1}
proc trace {mask} {
    global cells back
    set r 0; set c 0; set d 0; set lit 0
    while {$r>=0 && $c>=0 && $r<7 && $c<7} {
        set pos [expr {7*$r+$c}]
        if {[info exists seen($pos,$d)]} {return 0}
        set seen($pos,$d) 1
        if {$pos==18} {set lit [expr {$lit|1}]}
        if {$pos==46} {set lit [expr {$lit|2}]}
        set i [lsearch -exact $cells $pos]
        if {$i>=0} {
            set slope [expr {[lindex $back $i] ^ (($mask>>$i)&1)}]
            set d [expr {$d ^ ($slope ? 1 : 3)}]
        }
        incr r [lindex {0 1 0 -1} $d]
        incr c [lindex {1 0 -1 0} $d]
    }
    return [expr {$r==6 && $c==7 && $lit==3}]
}
set fewest 13
for {set mask 0} {$mask<4096} {incr mask} {
    set ids {}
    for {set i 0} {$i<12} {incr i} {
        if {$mask & (1<<$i)} {lappend ids [expr {$i+1}]}
    }
    if {[llength $ids] < $fewest && [trace $mask]} {
        set best $ids
        set fewest [llength $ids]
    }
}
if {$fewest==13} {puts "NO SOLUTION"} else {puts [linsert $best 0 $fewest]}
