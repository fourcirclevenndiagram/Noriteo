use strict;
use warnings;
my @time = (1,3,6,8,12,16);
my %memo;

sub solve {
    my ($far,$back) = @_;
    return (0,1) if $far == 63;
    my $key = "$far,$back";
    return @{$memo{$key}} if exists $memo{$key};
    my ($best,$count) = (100000,0);
    for my $i (0..5) {
        next if (($far >> $i) & 1) != $back;
        my @partners = $back ? ($i) : ($i+1..5);
        for my $j (@partners) {
            next if !$back && ($far & (1 << $j));
            my $group = (1 << $i) | (1 << $j);
            next if $group == 9 || $group == 6 || $group == 48; # AD BC EF
            my ($rest,$ways) = solve($far ^ $group, 1-$back);
            my $total = $rest + $time[$j];
            if ($total < $best) { ($best,$count) = ($total,$ways) }
            elsif ($total == $best) { $count += $ways }
        }
    }
    $memo{$key} = [$best,$count];
    return ($best,$count);
}
print join(" ", solve(0,0)), "\n";
