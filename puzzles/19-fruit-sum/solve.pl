use strict;
use warnings;
# The sum of two four-digit numbers starts with 1 if it has five digits.
my $m = 1;
for my $l (2..9) {
    for my $k (2..$l-1) {
        for my $i (0..9) {
            for my $w (0..9) {
                my $kiwi = 1000*$k + 101*$i + 10*$w;
                next if $kiwi % 4;
                for my $e (0..9) {
                    my $lime = 1000*$l + 100*$i + 10*$m + $e;
                    my $sum = $lime + $kiwi;
                    next unless int($sum/100) == 100*$m + 10*$e + $l;
                    my ($o,$n) = (int($sum/10)%10, $sum%10);
                    my %used = map { $_ => 1 } ($l,$i,$m,$e,$k,$w,$o,$n);
                    print "$lime + $kiwi = $sum\n" if keys(%used) == 8;
                }
            }
        }
    }
}
