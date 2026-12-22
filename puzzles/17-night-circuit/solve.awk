# Night Circuit: A에서 출발해 모든 정점을 한 번씩 방문한 뒤 A로 돌아오는 최저 비용 순회를 구한다.
# path는 방문 문자열, u는 현재 정점, total은 누적 비용이다. 여분 인자는 AWK 지역 변수 관용구다.
function visit(path,u,total,    v,letter) {
    # 모든 이동 비용이 음수가 아니므로 현재 최적값 이상의 경로는 중단한다.
    if (total>=best) return
    # 7개 정점을 방문했다면 마지막 A 복귀 비용까지 더해 최적해를 갱신한다.
    if (length(path)==7) {
        total+=cost[u,1]
        if (total<best) {best=total; winner=path "A"}
        return
    }
    for (v=2; v<=7; v++) {
        letter=substr(names,v,1)
        # index()가 0이 아니면 이미 방문했다는 뜻이다. E는 B 뒤에, D는 F 뒤에만 가고 C-G 연결은 금지한다.
        if (index(path,letter)) continue
        if (letter=="E" && !index(path,"B")) continue
        if (letter=="D" && !index(path,"F")) continue
        if ((u==3 && v==7) || (u==7 && v==3)) continue
        # AWK는 공백으로 붙인 문자열 표현식을 이어 붙인다. 다음 정점과 비용을 재귀 호출에 전달한다.
        visit(path letter,v,total+cost[u,v])
    }
}
BEGIN {
    names="ABCDEFG"; best=100000
    row[1]="0 9 2 14 8 2 5"
    row[2]="5 0 5 4 2 12 13"
    row[3]="10 7 0 7 16 7 16"
    row[4]="13 6 13 0 11 9 11"
    row[5]="6 4 12 4 0 6 15"
    row[6]="15 2 17 4 4 0 16"
    row[7]="3 12 12 12 11 6 0"
    # 각 행을 split하여 방향별 비용을 cost[i,j] 연관 배열에 저장한다.
    for (i=1; i<=7; i++) {
        split(row[i],a," ")
        for (j=1; j<=7; j++) cost[i,j]=a[j]
    }
    visit("A",1,0)
    print best,winner
}
