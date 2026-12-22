# 스카이라인: 5×5 격자의 행/열에 1~5가 중복 없이 나타나고 좌우 및 상단 가시성 단서를 만족하는 배치를 찾는다.
use strict;
use warnings;
# 0은 그 방향의 해당 행 또는 열에 단서가 없다는 뜻이다. allowed는 행 후보 배열이다.
my @left = (0,2,2,0,0);
my @right = (0,3,2,0,2);
my @top = (3,0,0,0,2);
my (@allowed, @rows, %used);

# 인수 목록 @_을 순회하며 지금까지보다 큰 높이가 나타날 때마다 보이는 건물 수를 증가시킨다.
sub visible {
    my ($high, $count) = (0, 0);
    for (@_) { if ($_ > $high) { $high = $_; ++$count } }
    return $count;
}
# 높이 1~5의 순열을 문자열로 재귀 생성하고 각 행의 좌우 단서에 맞는 후보만 저장한다.
sub generate {
    my ($s) = @_;
    if (length($s) == 5) {
        # split //는 문자열을 문자 배열로 나눈다. reverse로 오른쪽에서 읽는 방향을 만든다.
        my @v = split //, $s;
        for my $r (0..4) {
            next if $left[$r] && visible(@v) != $left[$r];
            next if $right[$r] && visible(reverse @v) != $right[$r];
            push @{$allowed[$r]}, $s;
        }
        return;
    }
    # index가 음수인 경우(아직 등장하지 않은 숫자)만 뒤에 붙여 순열을 생성한다.
    for (1..5) { generate($s.$_) if index($s, $_) < 0 }
}
# r번째 행에서 가능한 후보를 선택하는 백트래킹이다.
sub search {
    my ($r) = @_;
    # 다섯 행 배치가 완료되면 위쪽 단서를 검사한다. 그 열의 각 숫자는 substr로 추출한다.
    if ($r == 5) {
        for my $c (0..4) {
            next unless $top[$c];
            return if visible(map {substr($_,$c,1)} @rows) != $top[$c];
        }
        print join(" ", @rows), "\n";
        return;
    }
    for my $s (@{$allowed[$r]}) {
        # 열 번호와 높이를 이어 붙인 키로 중복 여부를 기록한다(둘 다 한 자리라 충돌하지 않음).
        my @keys = map { $_ . substr($s,$_,1) } 0..4;
        next if grep { $used{$_} } @keys;
        # 현재 행의 열별 높이를 표시하고 재귀한 뒤 해시 슬라이스 delete로 표시를 되돌린다.
        $used{$_} = 1 for @keys;
        $rows[$r] = $s;
        search($r+1);
        delete @used{@keys};
    }
}
generate("");
search(0);
