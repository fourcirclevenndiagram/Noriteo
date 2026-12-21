# Keep four independent sets for columns, diagonals and regions.
function search(r,path,    c,g,u,d) {
    if (r==9) {print path; return}
    for (c=1; c<=8; c++) {
        g=substr(region[r],c,1)
        u=r+c; d=r-c
        if (col[c] || area[g] || up[u] || down[d]) continue
        col[c]=area[g]=up[u]=down[d]=1
        search(r+1,path c)
        col[c]=area[g]=up[u]=down[d]=0
    }
}
BEGIN {
    split("DDDEEHHH DDDEEHHH GGGAHHHH GGAAAHFF GAAAAFFF AAAAAFFB AAACCCBB ACCCCCCB",region)
    search(1,"")
}
