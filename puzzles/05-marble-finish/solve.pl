#!/usr/bin/env perl
# [마블 도착 순위] 여섯 선수의 순열을 재귀적으로 만들고 각 선수의 순위 조건을 검사한다.
use strict;
use warnings;

sub matches {
    my ($order) = @_;
    # split으로 선수 문자를 나누고 map의 index로 각 선수의 0부터 시작하는 위치를 구한다.
    my ($a,$b,$c,$d,$e,$f)=map { index($order,$_) } split //,"ABCDEF";
    # c==a+2는 C가 A보다 두 자리 뒤, d+1==f는 F가 D 바로 다음임을, < 비교는 앞뒤 관계를 검사한다.
    return $c==$a+2 && $b<$e && $d+1==$f && $a!=0
        && $b<$d && $e<$c && $f>$c;
}

# permute의 인수는 완성 중인 문자열과 아직 배치할 선수 목록이다.
sub permute {
    my ($prefix,@remaining)=@_;
    # 목록이 비어 있으면 순위가 완성됐으므로 단서에 맞는 경우 출력한다.
    if (!@remaining) {
        print "$prefix\n" if matches($prefix);
        return;
    }
    # 각 가지에서 새로운 목록 @next를 복제한 후 splice로 선택할 한 선수를 제거한다.
    for my $i (0..$#remaining) {
        my @next=@remaining;
        my ($label)=splice @next,$i,1;
        # 문자열 연결 연산자(.)로 선택한 선수를 prefix 뒤에 붙여 다음 재귀 호출로 전달한다.
        permute($prefix.$label,@next);
    }
}
# 빈 순서와 모든 선수 목록으로 시작한다. 최대 6!개의 순열을 탐색한다.
permute("",split //,"ABCDEF");
