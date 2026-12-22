#!/usr/bin/env perl
# [시계 금고] 가능한 다섯 자리 정수를 순회한다. strict와 warnings로 변수 선언 실수 등을 점검한다.
use strict;
use warnings;

# Search five-digit codes in ascending order.
# 10000부터 99999까지 탐색하면 첫 자리가 0인 경우가 자동으로 제거된다.
for my $code (10000..99999) {
    # split //는 문자열을 한 문자씩 나눈다. Perl은 숫자 문자열에 산술 연산을 적용할 수 있다.
    my ($a,$b,$c,$d,$e) = split //, $code;
    # 해시 %seen의 키를 숫자로 삼아 등장 횟수를 센다. $_는 for가 현재 순회하는 값이다.
    my %seen;
    $seen{$_}++ for ($a,$b,$c,$d,$e);
    # 해시의 키 수가 정확히 5개면 중복이 없다. next unless는 조건이 거짓인 후보를 건너뛴다.
    next unless keys(%seen) == 5;
    # 숫자의 합과 관계식을 순차적으로 검증하여 조건을 모두 통과한 17의 배수만 출력한다.
    next unless $a+$b+$c+$d+$e == 23;
    next unless $a == 2*$e && $b == $d+3 && $c == $a-$d;
    next unless $code % 17 == 0;
    print "$code\n";
}
