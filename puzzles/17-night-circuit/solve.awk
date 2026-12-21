function visit(path,u,total,    v,letter) {
    if (total>=best) return
    if (length(path)==7) {
        total+=cost[u,1]
        if (total<best) {best=total; winner=path "A"}
        return
    }
    for (v=2; v<=7; v++) {
        letter=substr(names,v,1)
        if (index(path,letter)) continue
        if (letter=="E" && !index(path,"B")) continue
        if (letter=="D" && !index(path,"F")) continue
        if ((u==3 && v==7) || (u==7 && v==3)) continue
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
    for (i=1; i<=7; i++) {
        split(row[i],a," ")
        for (j=1; j<=7; j++) cost[i,j]=a[j]
    }
    visit("A",1,0)
    print best,winner
}
