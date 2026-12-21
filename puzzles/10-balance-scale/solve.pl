use strict;
use warnings;
my @weights=(2,5,9,14,23);
my $fewest=6;my @best;
for my $mask(0..242){
    my $code=$mask;my($sum,$count)=(0,0);my @signs;
    for my $w(@weights){
        my $sign=$code%3-1;$code=int($code/3);
        push @signs,$sign;$sum+=$sign*$w;$count++ if $sign;
    }
    if($sum==29&&$count<$fewest){$fewest=$count;@best=@signs;}
}
print $fewest==6?"NO SOLUTION\n":join(" ",$fewest,@best)."\n";
