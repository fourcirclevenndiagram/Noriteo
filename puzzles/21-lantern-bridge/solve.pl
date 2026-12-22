# Lantern Bridge: 비트마스크와 재귀 메모이제이션으로 최소 시간 및 최적 방법 수를 구한다.
use strict;
use warnings;
my @time = (1,3,6,8,12,16);
my %memo;

# far는 건너편 사람의 비트 집합, back은 복귀 여부다. 63이면 전원이 도착했다.
sub solve {
    my ($far,$back) = @_;
    return (0,1) if $far == 63;
    # 두 값으로 해시 키를 만들고 배열 참조로 기록한 기존 두 반환값을 역참조하여 읽는다.
    my $key = "$far,$back";
    return @{$memo{$key}} if exists $memo{$key};
    my ($best,$count) = (100000,0);
    for my $i (0..5) {
        # 현재 이동 방향에 해당하는 편의 사람만 선택한다.
        next if (($far >> $i) & 1) != $back;
        # 복귀는 i 한 명, 전진은 i보다 큰 j 후보를 선택하여 순서 중복을 없앤다.
        my @partners = $back ? ($i) : ($i+1..5);
        for my $j (@partners) {
            next if !$back && ($far & (1 << $j));
            # 이동할 사람들의 비트를 OR하고 금지 조합 AD, BC, EF을 제외한다.
            my $group = (1 << $i) | (1 << $j);
            next if $group == 9 || $group == 6 || $group == 48; # AD BC EF
            # XOR로 이동한 사람의 위치를 반전시키고 방향을 바꿔 다음 상태의 비용과 방법 수를 얻는다.
            my ($rest,$ways) = solve($far ^ $group, 1-$back);
            my $total = $rest + $time[$j];
            # 더 짧은 시간이라면 방법 수를 바꾸고 동일한 시간이라면 합산한다.
            if ($total < $best) { ($best,$count) = ($total,$ways) }
            elsif ($total == $best) { $count += $ways }
        }
    }
    $memo{$key} = [$best,$count];
    return ($best,$count);
}
print join(" ", solve(0,0)), "\n";
