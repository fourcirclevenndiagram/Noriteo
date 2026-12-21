use strict;
use warnings;
my @g=([4,8,1,3,5],[3,2,9,2,4],[7,1,6,8,2],[2,5,4,3,9],[6,2,7,1,5]);
my (@dp,@path);
for my $r(0..4){for my $c(0..4){
    if(!$r&&!$c){$dp[0][0]=$g[0][0];$path[0][0]="";next;}
    my $up=$r&&(!$c||$dp[$r-1][$c]>=$dp[$r][$c-1]);
    my($y,$x)=($r-($up?1:0),$c-($up?0:1));
    $dp[$r][$c]=$dp[$y][$x]+$g[$r][$c];
    $path[$r][$c]=$path[$y][$x].($up?"D":"R");
}}
print "$dp[4][4] $path[4][4]\n";
