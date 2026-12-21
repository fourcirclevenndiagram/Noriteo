use strict;
use warnings;
my @edges=(["A","B",4],["A","C",2],["A","D",8],["B","C",1],["B","E",7],
["C","D",3],["C","E",6],["D","E",2],["D","F",5],["E","F",1],["E","G",4],["F","G",2]);
my %g;
for my $e(@edges){
    my($a,$b,$w)=@$e;push @{$g{$a}},[$b,$w];push @{$g{$b}},[$a,$w];
}
my %dist=(A=>0);my %path=(A=>"A");my %done;
while(1){
    my ($u)=sort {$dist{$a}<=>$dist{$b}} grep{!$done{$_}} keys %dist;
    unless(defined $u){print "NO PATH\n";last;}
    if($u eq "G"){print "$dist{$u} $path{$u}\n";last;}
    $done{$u}=1;
    for my $e(@{$g{$u}}){
        my($v,$w)=@$e;my $cost=$dist{$u}+$w;
        if(!exists($dist{$v})||$cost<$dist{$v}){$dist{$v}=$cost;$path{$v}=$path{$u}.$v;}
    }
}
