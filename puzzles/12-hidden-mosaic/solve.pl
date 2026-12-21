use strict;
use warnings;
my @length=(3,2,3,2,3);my @clue=("1","31","111","13","1");my @rows;
sub valid {
    for my $c(0..4){
        my $bits=join "",map { ($_>>$c)&1 } @rows;
        my $got=join "",map { length($_) } $bits=~/(1+)/g;
        return 0 if $got ne $clue[$c];
    }
    return 1;
}
sub search {
    my($r)=@_;
    if($r==5){
        if(valid()){print join(" ",map {my $m=$_;join "",map{($m>>$_)&1}0..4} @rows),"\n";}
        return;
    }
    for my $s(0..5-$length[$r]){
        $rows[$r]=((1<<$length[$r])-1)<<$s;search($r+1);
    }
}
search(0);
