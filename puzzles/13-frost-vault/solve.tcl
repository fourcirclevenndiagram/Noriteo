set board [join {
    ######### #S..#..## ###...c## #....a#.# ##......#
    ##.b.#.## ##......# ##.#...G# #########
} ""]
set start [string first S $board]
set queue [list [list $start 0 ""]]
set seen($start,0) 1
for {set head 0} {$head < [llength $queue]} {incr head} {
    lassign [lindex $queue $head] pos mask path
    if {[string index $board $pos] eq "G" && $mask == 7} {
        puts "[string length $path] $path"
        exit
    }
    foreach step {1 9 -1 -9} move {R D L U} {
        set at $pos
        set bits $mask
        while {[string index $board [expr {$at+$step}]] ne "#"} {
            incr at $step
            set gem [string first [string index $board $at] abc]
            if {$gem >= 0} {set bits [expr {$bits | (1 << $gem)}]}
        }
        if {![info exists seen($at,$bits)]} {
            set seen($at,$bits) 1
            lappend queue [list $at $bits $path$move]
        }
    }
}
puts "NO SOLUTION"
