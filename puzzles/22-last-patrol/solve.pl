use strict;
use warnings;
my @board = ("S.....","..#1..",".2....","...#..","...3..","G4....");
my $tiles = join("",@board);
my $size = length($tiles) - ($tiles =~ tr/#/#/);
my @moves = ([0,1,"R"],[1,0,"D"],[0,-1,"L"],[-1,0,"U"]);
my %used = ("0,0"=>1);
my ($best,$winner) = (100,"");

sub walk {
    my ($r,$c,$gate,$path,$turns) = @_;
    return if $turns >= $best;
    if (substr($board[$r],$c,1) eq "G") {
        ($best,$winner) = ($turns,$path) if length($path)+1==$size && $gate==5;
        return;
    }
    for my $move (@moves) {
        my ($dy,$dx,$d) = @$move;
        my ($y,$x) = ($r+$dy,$c+$dx);
        next if $y<0 || $y>=6 || $x<0 || $x>=6 || $used{"$y,$x"};
        my $tile = substr($board[$y],$x,1);
        my $is_gate = $tile =~ /[1-4]/ ? 1 : 0;
        next if $tile eq "#" || ($is_gate && $tile != $gate);
        my $bend = length($path) && substr($path,-1) ne $d ? 1 : 0;
        local $used{"$y,$x"} = 1;
        walk($y,$x,$gate+$is_gate,$path.$d,$turns+$bend);
    }
}
walk(0,0,1,"",0);
print $winner ? "$best $winner\n" : "NO SOLUTION\n";
