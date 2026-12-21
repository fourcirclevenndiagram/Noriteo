#!/usr/bin/env perl
use strict;
use warnings;

# Search five-digit codes in ascending order.
for my $code (10000..99999) {
    my ($a,$b,$c,$d,$e) = split //, $code;
    my %seen;
    $seen{$_}++ for ($a,$b,$c,$d,$e);
    next unless keys(%seen) == 5;
    next unless $a+$b+$c+$d+$e == 23;
    next unless $a == 2*$e && $b == $d+3 && $c == $a-$d;
    next unless $code % 17 == 0;
    print "$code\n";
}
