# Last Patrol: 전체 이동 가능 칸을 중복 없이 지나고 숫자 체크포인트를 순서대로 방문하는 최소 회전 경로를 구한다.
use strict;
use warnings;
my @board = ("S.....","..#1..",".2....","...#..","...3..","G4....");
my $tiles = join("",@board);
# tr/#/#/는 벽 문자를 같은 문자로 바꾸면서 개수를 반환한다. 전체 길이에서 빼면 이동 가능 칸 수다.
my $size = length($tiles) - ($tiles =~ tr/#/#/);
my @moves = ([0,1,"R"],[1,0,"D"],[0,-1,"L"],[-1,0,"U"]);
my %used = ("0,0"=>1);
my ($best,$winner) = (100,"");

# 좌표, 다음 체크포인트, 경로 문자열, 회전 수를 전달하는 재귀 함수이다.
sub walk {
    my ($r,$c,$gate,$path,$turns) = @_;
    # 최적 회전 수 이상이면 가지치기한다.
    return if $turns >= $best;
    # G에 도착 시 전체 칸 방문 여부와 다음 체크포인트 번호가 5인지 확인한다.
    if (substr($board[$r],$c,1) eq "G") {
        ($best,$winner) = ($turns,$path) if length($path)+1==$size && $gate==5;
        return;
    }
    for my $move (@moves) {
        my ($dy,$dx,$d) = @$move;
        my ($y,$x) = ($r+$dy,$c+$dx);
        # 격자 외부와 방문 칸을 먼저 제외한다. 그 다음 벽 또는 순서가 다른 체크포인트를 제외한다.
        next if $y<0 || $y>=6 || $x<0 || $x>=6 || $used{"$y,$x"};
        my $tile = substr($board[$y],$x,1);
        my $is_gate = $tile =~ /[1-4]/ ? 1 : 0;
        next if $tile eq "#" || ($is_gate && $tile != $gate);
        # 첫 이동이 아니면서 직전 방향 문자가 달라질 때 1회 회전한다.
        my $bend = length($path) && substr($path,-1) ne $d ? 1 : 0;
        # local은 동적 범위에서 해시 원소를 임시 변경해 호출이 끝난 뒤 이전 값으로 복원한다. 백트래킹 표시를 자동으로 복구하는 관용구다.
        local $used{"$y,$x"} = 1;
        walk($y,$x,$gate+$is_gate,$path.$d,$turns+$bend);
    }
}
walk(0,0,1,"",0);
print $winner ? "$best $winner\n" : "NO SOLUTION\n";
