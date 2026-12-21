# Enumerate sorted four-element combinations (495 possibilities).
BEGIN {
    n=split("6 4 8 5 3 7 2 9 4 6 5 3", weight, " ")
    split("13 8 18 11 6 17 4 20 10 14 12 7", value, " ")
    priority[3]=1; priority[6]=1; priority[8]=1
    chilled[2]=1; chilled[5]=1; chilled[7]=1; chilled[12]=1
    best=-1
    for (a=1;a<=n;a++)
        for (b=a+1;b<=n;b++)
            for (c=b+1;c<=n;c++)
                for (d=c+1;d<=n;d++) {
                    w=weight[a]+weight[b]+weight[c]+weight[d]
                    if (w>20) continue
                    if (!(a in priority || b in priority || c in priority || d in priority)) continue
                    if (!(a in chilled || b in chilled || c in chilled || d in chilled)) continue
                    v=value[a]+value[b]+value[c]+value[d]
                    if (v>best) {
                        best=v; best_weight=w
                        ids=sprintf("%c %c %c %c",64+a,64+b,64+c,64+d)
                    }
                }
    if (best<0) print "NO SOLUTION"
    else print best,best_weight,ids
}
