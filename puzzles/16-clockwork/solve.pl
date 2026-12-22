# Clockwork: 경과 시간 후보를 모두 순회하여 표시값이 다른 시계가 하나인 시간을 출력한다.
use strict;
use warnings;
# 두 배열의 같은 인덱스는 동일한 시계의 주기와 표시값이다.
my @period = (5,7,9,11,13);
my @reading = (4,6,1,8,9);
# Perl의 .. 범위 연산은 양쪽 끝을 포함한다.
for my $t (1..5000) {
    # grep은 $_로 현재 인덱스를 받아 조건이 참인(나머지가 다른) 인덱스만 남긴다.
    my @wrong = grep { $t % $period[$_] != $reading[$_] } 0..4;
    # 배열을 숫자 문맥에서 비교하면 원소 수가 된다. chr은 해당 인덱스를 A~E로 바꾼다.
    print "$t ", chr(65 + $wrong[0]), "\n" if @wrong == 1;
}
