# Fruit Sum: 덧셈과 숫자 중복 조건으로 LIME + KIWI = MELON을 만족시키는 숫자들을 구한다.
use strict;
use warnings;
# The sum of two four-digit numbers starts with 1 if it has five digits.
# 두 4자리 수의 합이 5자리이면 첫자리는 1이므로 M을 고정한다.
my $m = 1;
# L과 K는 2 이상이며 K<L로 제한한다.
for my $l (2..9) {
    for my $k (2..$l-1) {
        for my $i (0..9) {
            for my $w (0..9) {
                # 자릿값 1000*K+100*I+10*W+I을 만들고 4의 배수만 남긴다.
                my $kiwi = 1000*$k + 101*$i + 10*$w;
                next if $kiwi % 4;
                for my $e (0..9) {
                    my $lime = 1000*$l + 100*$i + 10*$m + $e;
                    my $sum = $lime + $kiwi;
                    # 합의 상위 세 자리가 MEL과 일치하는지 검사한다. int는 소수 부분을 제거한다.
                    next unless int($sum/100) == 100*$m + 10*$e + $l;
                    # O,N은 합의 십의 자리, 일의 자리다. map으로 모든 숫자를 해시 키에 넣고 8개인지 확인한다.
                    my ($o,$n) = (int($sum/10)%10, $sum%10);
                    my %used = map { $_ => 1 } ($l,$i,$m,$e,$k,$w,$o,$n);
                    print "$lime + $kiwi = $sum\n" if keys(%used) == 8;
                }
            }
        }
    }
}
