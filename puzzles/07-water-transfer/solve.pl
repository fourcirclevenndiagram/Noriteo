# [물 옮기기] 물통 수량을 상태로 갖는 그래프에서 BFS를 실행하여 최소 붓기 순서를 구한다.
use strict;
use warnings;
# @cap은 용량, @q는 [수량 배열 참조, 이동 목록 배열 참조]의 큐다. %seen은 문자열 상태의 방문 기록이다.
my @cap=(10,7,3);
my @q=([ [10,0,0], [] ]);
my %seen=("10,0,0"=>1);
while(@q){
    # shift는 배열의 첫 원소를 제거해 반환한다. @{...}로 큐 항목의 배열 참조를 목록으로 풀어 읽는다.
    my ($s,$path)=@{shift @q};
    # 수량 배열을 쉼표로 이어 목표와 문자열 eq 비교한다. BFS에서 첫 목표는 최소 이동이다.
    if(join(",",@$s) eq "5,5,0"){
        print join(" ",scalar(@$path),@$path),"\n";exit;
    }
    # 출발·도착 물통의 조합을 만들고 동일한 물통은 제외한다.
    for my $i(0..2){for my $j(0..2){
        next if $i==$j;
        # 목적 물통의 여유 용량을 계산하여 출발 물통의 수량과 비교한다. 작은 쪽이 실제로 옮길 양이다.
        my $room=$cap[$j]-$s->[$j];
        my $amount=$s->[$i]<$room?$s->[$i]:$room;
        next unless $amount;
        # 원래 상태를 복사한 뒤 두 수량만 변경한다.
        my @t=@$s;$t[$i]-=$amount;$t[$j]+=$amount;
        # 해시 값 후위 증가(++ )는 이전 방문 횟수가 0이 아니면 건너뛰면서 방문도 표시한다.
        next if $seen{join(",",@t)}++;
        # chr로 물통 번호를 A~C 문자로 바꾸고 새 상태 및 기존 경로 뒤에 이번 이동을 붙여 큐에 넣는다.
        my $move=chr(65+$i).chr(65+$j);
        push @q,[\@t,[@$path,$move]];
    }}
}
print "NO SOLUTION\n";
