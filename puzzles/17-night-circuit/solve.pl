# Night Circuit: Perl 재귀 탐색으로 순서 및 금지 간선 조건을 지키는 최저 비용 순회를 구한다.
use strict;
use warnings;
# 배열 참조를 원소로 갖는 배열로 방향성 비용 행렬을 나타낸다.
my @cost = (
    [0,9,2,14,8,2,5], [5,0,5,4,2,12,13], [10,7,0,7,16,7,16],
    [13,6,13,0,11,9,11], [6,4,12,4,0,6,15],
    [15,2,17,4,4,0,16], [3,12,12,12,11,6,0]
);
my ($best, $winner) = (100000, "");
# path는 경로 문자열, sum은 누적 비용이다. substr(...,-1)은 마지막 문자다.
sub visit {
    my ($path,$sum) = @_;
    my $last = substr($path,-1);
    my $u = ord($last) - 65;
    # 모든 정점 방문 시 A 복귀 비용을 포함하여 최저값과 경로를 갱신한다.
    if (length($path) == 7) {
        $sum += $cost[$u][0];
        ($best,$winner) = ($sum,$path."A") if $sum < $best;
        return;
    }
    # 기존 문자열에 포함된 문자와 순서 제약을 어기는 정점을 제외한다.
    for my $v ("B".."G") {
        next if index($path,$v) >= 0;
        next if $v eq "E" && index($path,"B") < 0;
        next if $v eq "D" && index($path,"F") < 0;
        # 정규식은 정확히 CG 또는 GC인 연결을 거른다. 점 연산자는 문자열 결합이다.
        next if ($last.$v) =~ /^(CG|GC)$/;
        # 새 문자와 간선 비용을 전달하며 모든 유효 경로를 탐색한다.
        visit($path.$v, $sum+$cost[$u][ord($v)-65]);
    }
}
visit("A",0);
print "$best $winner\n";
