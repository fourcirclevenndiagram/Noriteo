use strict;
use warnings;
my @cost = (
    [0,9,2,14,8,2,5], [5,0,5,4,2,12,13], [10,7,0,7,16,7,16],
    [13,6,13,0,11,9,11], [6,4,12,4,0,6,15],
    [15,2,17,4,4,0,16], [3,12,12,12,11,6,0]
);
my ($best, $winner) = (100000, "");
sub visit {
    my ($path,$sum) = @_;
    my $last = substr($path,-1);
    my $u = ord($last) - 65;
    if (length($path) == 7) {
        $sum += $cost[$u][0];
        ($best,$winner) = ($sum,$path."A") if $sum < $best;
        return;
    }
    for my $v ("B".."G") {
        next if index($path,$v) >= 0;
        next if $v eq "E" && index($path,"B") < 0;
        next if $v eq "D" && index($path,"F") < 0;
        next if ($last.$v) =~ /^(CG|GC)$/;
        visit($path.$v, $sum+$cost[$u][ord($v)-65]);
    }
}
visit("A",0);
print "$best $winner\n";
