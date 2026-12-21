use strict;
use warnings;
my @cells = (6,7,8,16,19,22,26,29,30,34,41,44);
my @back = (1,1,1,1,0,0,1,0,1,1,1,1);
my %id = map { $cells[$_] => $_ } 0..11;
my @dy = (0,1,0,-1);
my @dx = (1,0,-1,0);

sub trace {
    my ($mask) = @_;
    my ($r,$c,$d,$lit) = (0,0,0,0);
    my %seen;
    while ($r>=0 && $c>=0 && $r<7 && $c<7) {
        my $pos = 7*$r+$c;
        return 0 if $seen{"$pos,$d"}++;
        $lit |= 1 if $pos == 18;
        $lit |= 2 if $pos == 46;
        if (exists $id{$pos}) {
            my $i = $id{$pos};
            my $slant = $back[$i] ^ (($mask>>$i)&1);
            $d ^= ($slant ? 1 : 3);
        }
        $r += $dy[$d]; $c += $dx[$d];
    }
    return $r==6 && $c==7 && $lit==3;
}
my $best;
for my $mask (0..4095) {
    my @ids = grep { $mask & (1<<($_-1)) } 1..12;
    next if defined($best) && @ids >= @$best;
    $best = [@ids] if trace($mask);
}
print defined($best) ? join(" ",scalar(@$best),@$best)."\n" : "NO SOLUTION\n";
