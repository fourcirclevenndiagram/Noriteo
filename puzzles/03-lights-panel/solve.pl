#!/usr/bin/env perl
# [전등 끄기] 첫 행의 누름 조합 16개를 검사하고 다음 행들의 선택을 강제하여 최소 누름 수를 구한다.
use strict;
use warnings;

# 배열 원소가 행 배열의 참조인 2차원 보드다. delta에는 본인 칸과 네 이웃의 좌표 변화량을 넣는다.
my @initial = ([0,1,0,1],[0,1,1,0],[1,1,0,0],[1,0,0,0]);
my @delta = ([0,0],[-1,0],[1,0],[0,-1],[0,1]);

sub press {
    # @_는 서브루틴으로 전달한 인수 배열이다. $board는 보드 배열의 참조다.
    my ($board,$r,$c) = @_;
    for my $d (@delta) {
        my ($y,$x)=($r+$d->[0],$c+$d->[1]);
        next if $y<0 || $y>=4 || $x<0 || $x>=4;
        # -> 로 참조 대상의 원소에 접근하고 XOR 1로 전등을 반전한다.
        $board->[$y][$x] ^= 1;
    }
}

my $best;
# 첫 행 네 버튼을 누를지 말지 비트 마스크 0~15로 표현한다.
for my $mask (0..15) {
    # map과 [@$_]로 행마다 새 배열을 만들어 초기 보드를 복제한다.
    my @board = map { [@$_] } @initial;
    my @moves;
    # 익명 서브루틴 $click은 현재 @board와 @moves에 접근하는 클로저이며, 실제 누름과 기록을 한 번에 처리한다.
    my $click = sub {
        my ($r,$c) = @_;
        press(\@board,$r,$c);
        push @moves, ($r+1).",".($c+1);
    };
    # 비트가 켜진 첫 행 버튼을 누른 뒤, 앞 행의 아직 켜진 전등마다 아래 칸을 누른다.
    for my $c (0..3) { $click->(0,$c) if $mask & (1<<$c); }
    for my $r (1..3) {
        for my $c (0..3) { $click->($r,$c) if $board[$r-1][$c]; }
    }
    # grep으로 마지막 행에서 켜진 전등을 찾는다. 모두 꺼진 경우에만 최소 누름 목록을 갱신한다.
    next if grep { $_ } @{$board[3]};
    $best=[@moves] if !defined($best) || @moves < @$best;
}
# $best는 최적 해의 배열 참조다. @$best는 원소 목록으로, scalar(@$best)는 개수로 읽는다.
if (defined $best) { print join(" ", scalar(@$best), @$best), "\n"; }
else { print "NO SOLUTION\n"; }
