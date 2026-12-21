set minutes {1 3 6 8 12 16}
proc solve {far back} {
    global minutes memo
    if {$far == 63} {return {0 1}}
    if {[info exists memo($far,$back)]} {return $memo($far,$back)}
    set best 100000
    set count 0
    for {set i 0} {$i<6} {incr i} {
        if {(($far >> $i) & 1) != $back} continue
        set first [expr {$back ? $i : $i+1}]
        set last [expr {$back ? $i : 5}]
        for {set j $first} {$j <= $last} {incr j} {
            if {!$back && ($far & (1 << $j))} continue
            set group [expr {(1 << $i) | (1 << $j)}]
            if {$group in {9 6 48}} continue
            lassign [solve [expr {$far ^ $group}] [expr {1-$back}]] rest ways
            set cost [expr {$rest + [lindex $minutes $j]}]
            if {$cost < $best} {
                set best $cost
                set count $ways
            } elseif {$cost == $best} {incr count $ways}
        }
    }
    return [set memo($far,$back) [list $best $count]]
}
puts [solve 0 0]
