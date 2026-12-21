# Generate each possible row once, then reject column duplicates.
function visible(s,    i,h,high,count) {
    for (i=1; i<=5; i++) {
        h=substr(s,i,1)+0
        if (h>high) { high=h; count++ }
    }
    return count
}
function generate(s,    i,r,rev) {
    if (length(s)<5) {
        for (i=1; i<=5; i++) if (!index(s,i)) generate(s i)
        return
    }
    for (i=5; i>=1; i--) rev=rev substr(s,i,1)
    for (r=1; r<=5; r++)
        if ((!L[r] || visible(s)==L[r]) && (!R[r] || visible(rev)==R[r]))
            options[r,++n[r]]=s
}
function search(r,    k,c,s,i,col) {
    if (r==6) {
        for (c=1; c<=5; c++) if (T[c]) {
            col=""
            for (i=1; i<=5; i++) col=col substr(row[i],c,1)
            if (visible(col)!=T[c]) return
        }
        print row[1],row[2],row[3],row[4],row[5]
        return
    }
    for (k=1; k<=n[r]; k++) {
        s=options[r,k]
        for (c=1; c<=5; c++) if (used[c,substr(s,c,1)]) break
        if (c<=5) continue
        row[r]=s
        for (c=1; c<=5; c++) used[c,substr(s,c,1)]=1
        search(r+1)
        for (c=1; c<=5; c++) used[c,substr(s,c,1)]=0
    }
}
BEGIN {
    split("0 2 2 0 0",L); split("0 3 2 0 2",R); split("3 0 0 0 2",T)
    generate(""); search(1)
}
