# 숨은 모자이크: 각 행의 연속 블록 길이와 열 단서가 일치하는 비트 배치를 완전 탐색한다.
use strict;
use warnings;
# 행 길이, 열별 연속 1 길이 문자열, 행 비트 마스크를 저장한다.
my @length=(3,2,3,2,3);my @clue=("1","31","111","13","1");my @rows;
# 열마다 모든 행의 해당 위치 비트를 모아 연속 1의 길이를 구한다.
sub valid {
    for my $c(0..4){
        # map에서 비트 시프트와 AND를 통해 각각의 행에서 c번째 비트를 읽어 문자열로 연결한다.
        my $bits=join "",map { ($_>>$c)&1 } @rows;
        # 정규표현식 /(1+)/g로 1이 연속하는 그룹을 모두 찾고 length 목록을 문자열로 연결해 단서와 비교한다.
        my $got=join "",map { length($_) } $bits=~/(1+)/g;
        return 0 if $got ne $clue[$c];
    }
    return 1;
}
# 행 인덱스 r을 증가시키는 재귀 함수로 전체 행 배치 조합을 만든다.
sub search {
    my($r)=@_;
    # 모든 행을 선택하면 valid로 열 단서를 확인하고, 정답의 비트들을 행마다 출력한다.
    if($r==5){
        if(valid()){print join(" ",map {my $m=$_;join "",map{($m>>$_)&1}0..4} @rows),"\n";}
        return;
    }
    # 길이만큼 1을 만든 마스크를 가능한 시작 위치로 이동시키고 다음 행을 탐색한다.
    for my $s(0..5-$length[$r]){
        $rows[$r]=((1<<$length[$r])-1)<<$s;search($r+1);
    }
}
search(0);
