#!/usr/bin/env perl
use strict;
use warnings;

my @initial = ([0,1,0,1],[0,1,1,0],[1,1,0,0],[1,0,0,0]);
my @delta = ([0,0],[-1,0],[1,0],[0,-1],[0,1]);

sub press {
    my ($board,$r,$c) = @_;
    for my $d (@delta) {
        my ($y,$x)=($r+$d->[0],$c+$d->[1]);
        next if $y<0 || $y>=4 || $x<0 || $x>=4;
        $board->[$y][$x] ^= 1;
    }
}

my $best;
for my $mask (0..15) {
    my @board = map { [@$_] } @initial;
    my @moves;
    my $click = sub {
        my ($r,$c) = @_;
        press(\@board,$r,$c);
        push @moves, ($r+1).",".($c+1);
    };
    for my $c (0..3) { $click->(0,$c) if $mask & (1<<$c); }
    for my $r (1..3) {
        for my $c (0..3) { $click->($r,$c) if $board[$r-1][$c]; }
    }
    next if grep { $_ } @{$board[3]};
    $best=[@moves] if !defined($best) || @moves < @$best;
}
if (defined $best) { print join(" ", scalar(@$best), @$best), "\n"; }
else { print "NO SOLUTION\n"; }
