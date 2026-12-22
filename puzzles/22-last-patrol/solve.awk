# Last Patrol: 벽을 제외한 모든 칸을 한 번 방문하고 1~4의 체크포인트를 순서대로 거쳐 G에 도착하는 최소 회전 경로를 DFS로 구한다.
# Each edge is precomputed. Invalid moves and walls never enter the DFS.
# u=현재 칸, gate=다음 체크포인트, path=방향 문자열, last=직전 방향, turns=회전 수다.
function walk(u,gate,path,last,turns,    i,v,tile,bend,d) {
    # 회전 수는 감소하지 않는다. 현재 최적값보다 크거나 같으면 더 볼 필요 없다.
    if (turns>=best) return
    # G에 도착하면 모든 칸 방문 및 체크포인트 완료(gate=5)를 확인한다. 시작 칸이 포함되어 경로 길이에 1을 더한다.
    if (cell[u]=="G") {
        if (length(path)+1==total && gate==5) {best=turns; winner=path}
        return
    }
    for (i=1; i<=degree[u]; i++) {
        v=dest[u,i]; tile=cell[v]
        # 이미 방문한 칸이나 순서가 맞지 않는 숫자 칸은 제외한다.
        if (used[v] || (tile ~ /[1-4]/ && tile+0!=gate)) continue
        d=direction[u,i]
        # 직전 이동과 다른 방향일 때만 회전 1을 더한다. 방문 표시 후 재귀, 복귀 후 해제한다.
        bend=(last!="" && d!=last)
        used[v]=1
        walk(v,gate+(tile ~ /[1-4]/),path d,d,turns+bend)
        used[v]=0
    }
}
BEGIN {
    board="S....." "..#1.." ".2...." "...#.." "...3.." "G4...."
    # 6×6을 일차원 배열로 펼친 뒤 R,D,L,U에 해당하는 인덱스 증분을 정의한다.
    split("1 6 -1 -6",step)
    for (u=1; u<=36; u++) {
        cell[u]=substr(board,u,1)
        if (cell[u]=="#") continue
        total++
        for (i=1; i<=4; i++) {
            v=u+step[i]
            if (v<1 || v>36 || substr(board,v,1)=="#") continue
            # 좌우 이동은 행 경계를 넘어갈 수 없으므로 행 번호가 같은지 확인한다.
            if ((i==1 || i==3) && int((u-1)/6)!=int((v-1)/6)) continue
            degree[u]++
            dest[u,degree[u]]=v
            direction[u,degree[u]]=substr("RDLU",i,1)
        }
    }
    best=100; used[1]=1
    walk(1,1,"","",0)
    if (winner!="") print best,winner
    else print "NO SOLUTION"
}
