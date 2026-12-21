# Each edge is precomputed. Invalid moves and walls never enter the DFS.
function walk(u,gate,path,last,turns,    i,v,tile,bend,d) {
    if (turns>=best) return
    if (cell[u]=="G") {
        if (length(path)+1==total && gate==5) {best=turns; winner=path}
        return
    }
    for (i=1; i<=degree[u]; i++) {
        v=dest[u,i]; tile=cell[v]
        if (used[v] || (tile ~ /[1-4]/ && tile+0!=gate)) continue
        d=direction[u,i]
        bend=(last!="" && d!=last)
        used[v]=1
        walk(v,gate+(tile ~ /[1-4]/),path d,d,turns+bend)
        used[v]=0
    }
}
BEGIN {
    board="S....." "..#1.." ".2...." "...#.." "...3.." "G4...."
    split("1 6 -1 -6",step)
    for (u=1; u<=36; u++) {
        cell[u]=substr(board,u,1)
        if (cell[u]=="#") continue
        total++
        for (i=1; i<=4; i++) {
            v=u+step[i]
            if (v<1 || v>36 || substr(board,v,1)=="#") continue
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
