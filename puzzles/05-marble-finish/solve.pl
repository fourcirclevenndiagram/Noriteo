#!/usr/bin/env perl
use strict;
use warnings;

sub matches {
    my ($order) = @_;
    my ($a,$b,$c,$d,$e,$f)=map { index($order,$_) } split //,"ABCDEF";
    return $c==$a+2 && $b<$e && $d+1==$f && $a!=0
        && $b<$d && $e<$c && $f>$c;
}

sub permute {
    my ($prefix,@remaining)=@_;
    if (!@remaining) {
        print "$prefix\n" if matches($prefix);
        return;
    }
    for my $i (0..$#remaining) {
        my @next=@remaining;
        my ($label)=splice @next,$i,1;
        permute($prefix.$label,@next);
    }
}
permute("",split //,"ABCDEF");
