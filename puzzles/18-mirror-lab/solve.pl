# Mirror Lab: 거울 방향 12개의 조합을 비트 연산으로 검사해 최소 뒤집기 개수를 찾는다.
use strict;
use warnings;
my @cells = (6,7,8,16,19,22,26,29,30,34,41,44);
my @back = (1,1,1,1,0,0,1,0,1,1,1,1);
# map으로 위치에서 거울 인덱스로 변환하는 해시를 구성한다.
my %id = map { $cells[$_] => $_ } 0..11;
my @dy = (0,1,0,-1);
my @dx = (1,0,-1,0);

# 좌표와 진행 방향은 0 기반이며 lit는 수정의 점등 비트마스크다.
sub trace {
    my ($mask) = @_;
    my ($r,$c,$d,$lit) = (0,0,0,0);
    my %seen;
    while ($r>=0 && $c>=0 && $r<7 && $c<7) {
        my $pos = 7*$r+$c;
        # 해시 키가 같은 위치와 방향을 다시 방문하면 무한 반복이므로 실패한다. ++는 이전 값 검사 후 증가시킨다.
        return 0 if $seen{"$pos,$d"}++;
        $lit |= 1 if $pos == 18;
        $lit |= 2 if $pos == 46;
        if (exists $id{$pos}) {
            my $i = $id{$pos};
            # 초기 거울 방향에 mask의 해당 비트를 XOR한 뒤 반사 규칙에 따라 방향을 바꾼다.
            my $slant = $back[$i] ^ (($mask>>$i)&1);
            $d ^= ($slant ? 1 : 3);
        }
        $r += $dy[$d]; $c += $dx[$d];
    }
    # 지정 출구 및 두 수정 점등 조건을 동시에 확인한다.
    return $r==6 && $c==7 && $lit==3;
}
my $best;
# grep으로 반전된 거울의 1 기반 번호만 모은다. 현재 최적보다 개수가 적을 때만 검사한다.
for my $mask (0..4095) {
    my @ids = grep { $mask & (1<<($_-1)) } 1..12;
    next if defined($best) && @ids >= @$best;
    $best = [@ids] if trace($mask);
}
print defined($best) ? join(" ",scalar(@$best),@$best)."\n" : "NO SOLUTION\n";
