# 별 네트워크: 양방향 가중 그래프에서 A→G 최단 경로를 다익스트라 알고리즘으로 찾는다.
use strict;
use warnings;
# 각 간선은 두 정점과 비용을 담은 익명 배열 참조이다.
my @edges=(["A","B",4],["A","C",2],["A","D",8],["B","C",1],["B","E",7],
["C","D",3],["C","E",6],["D","E",2],["D","F",5],["E","F",1],["E","G",4],["F","G",2]);
# 해시 %g는 정점별 인접 리스트이다. 양방향 연결을 위해 양 끝에 각각 저장한다.
my %g;
for my $e(@edges){
    my($a,$b,$w)=@$e;push @{$g{$a}},[$b,$w];push @{$g{$b}},[$a,$w];
}
# 최소 비용과 경로는 해시로 관리하며, %done에는 비용이 확정된 정점을 기록한다.
my %dist=(A=>0);my %path=(A=>"A");my %done;
while(1){
    # grep으로 미확정 정점을 선택하고 $a, $b의 비용을 수치 비교(<=>)하여 최소 정점을 고른다.
    my ($u)=sort {$dist{$a}<=>$dist{$b}} grep{!$done{$_}} keys %dist;
    # 도달 가능한 미확정 정점이 없으면 경로가 없다는 뜻이다. G를 먼저 꺼내면 최소 경로가 확정된다.
    unless(defined $u){print "NO PATH\n";last;}
    if($u eq "G"){print "$dist{$u} $path{$u}\n";last;}
    $done{$u}=1;
    for my $e(@{$g{$u}}){
        my($v,$w)=@$e;my $cost=$dist{$u}+$w;
        # 완화: 기존에 없거나 더 싼 비용으로 갈 수 있는 이웃의 거리와 문자열 경로(.)를 갱신한다.
        if(!exists($dist{$v})||$cost<$dist{$v}){$dist{$v}=$cost;$path{$v}=$path{$u}.$v;}
    }
}
