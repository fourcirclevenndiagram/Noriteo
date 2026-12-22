# 양팔 저울: 5개 추 각각에 -1,0,+1 부호를 주어 차이가 29이며 사용하는 추가 최소인 배치를 찾는다.
use strict;
use warnings;
my @weights=(2,5,9,14,23);
# 추 5개보다 큰 6은 초기 최솟값이자 해가 없는 상태를 나타낸다.
my $fewest=6;my @best;
# 0..242는 3^5가지 선택을 나타낸다. 각 수를 3진수 자릿값으로 해석한다.
for my $mask(0..242){
    my $code=$mask;my($sum,$count)=(0,0);my @signs;
    for my $w(@weights){
        # 3으로 나눈 나머지에 -1을 가하고 정수 몫을 저장하여 다음 자리를 추출한다.
        my $sign=$code%3-1;$code=int($code/3);
        # 부호와 가중치를 곱해 차이를 구하고 부호가 0이 아닐 때만 사용 개수를 증가시킨다.
        push @signs,$sign;$sum+=$sign*$w;$count++ if $sign;
    }
    # 목표 차이를 만족하는 후보 중 추 개수가 더 적은 배치만 기록한다.
    if($sum==29&&$count<$fewest){$fewest=$count;@best=@signs;}
}
# join으로 최소 추 개수와 부호를 연결하여 출력한다. 해가 없으면 별도 메시지를 출력한다.
print $fewest==6?"NO SOLUTION\n":join(" ",$fewest,@best)."\n";
