use strict;
use warnings;
my @period = (5,7,9,11,13);
my @reading = (4,6,1,8,9);
for my $t (1..5000) {
    my @wrong = grep { $t % $period[$_] != $reading[$_] } 0..4;
    print "$t ", chr(65 + $wrong[0]), "\n" if @wrong == 1;
}
