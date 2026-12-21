use strict;
use warnings;
my @left = (0,2,2,0,0);
my @right = (0,3,2,0,2);
my @top = (3,0,0,0,2);
my (@allowed, @rows, %used);

sub visible {
    my ($high, $count) = (0, 0);
    for (@_) { if ($_ > $high) { $high = $_; ++$count } }
    return $count;
}
sub generate {
    my ($s) = @_;
    if (length($s) == 5) {
        my @v = split //, $s;
        for my $r (0..4) {
            next if $left[$r] && visible(@v) != $left[$r];
            next if $right[$r] && visible(reverse @v) != $right[$r];
            push @{$allowed[$r]}, $s;
        }
        return;
    }
    for (1..5) { generate($s.$_) if index($s, $_) < 0 }
}
sub search {
    my ($r) = @_;
    if ($r == 5) {
        for my $c (0..4) {
            next unless $top[$c];
            return if visible(map {substr($_,$c,1)} @rows) != $top[$c];
        }
        print join(" ", @rows), "\n";
        return;
    }
    for my $s (@{$allowed[$r]}) {
        my @keys = map { $_ . substr($s,$_,1) } 0..4;
        next if grep { $used{$_} } @keys;
        $used{$_} = 1 for @keys;
        $rows[$r] = $s;
        search($r+1);
        delete @used{@keys};
    }
}
generate("");
search(0);
