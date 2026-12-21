set regions {
    DDDEEHHH DDDEEHHH GGGAHHHH GGAAAHFF
    GAAAAFFF AAAAAFFB AAACCCBB ACCCCCCB
}
proc search {r path} {
    global regions col up down area
    if {$r == 8} {puts $path; return}
    for {set c 0} {$c<8} {incr c} {
        set group [string index [lindex $regions $r] $c]
        set u [expr {$r+$c}]
        set d [expr {$r-$c}]
        if {[info exists col($c)] || [info exists up($u)] ||
            [info exists down($d)] || [info exists area($group)]} continue
        set col($c) 1; set up($u) 1; set down($d) 1; set area($group) 1
        search [expr {$r+1}] $path[expr {$c+1}]
        unset col($c) up($u) down($d) area($group)
    }
}
search 0 ""
