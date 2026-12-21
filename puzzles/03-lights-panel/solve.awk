# POSIX AWK row-chasing solver: only sixteen first-row patterns.
function press(r,c,    i,y,x) {
    board[r,c]=1-board[r,c]
    for (i=1;i<=4;i++) {
        y=r+dr[i]; x=c+dc[i]
        if (y>=1 && y<=4 && x>=1 && x<=4) board[y,x]=1-board[y,x]
    }
    moves=moves " " r "," c
    count++
}
BEGIN {
    split("0101 0110 1100 1000", rows, " ")
    dr[1]=-1; dc[1]=0
    dr[2]=1; dc[2]=0
    dr[3]=0; dc[3]=-1
    dr[4]=0; dc[4]=1
    best=17
    for (mask=0;mask<16;mask++) {
        count=0; moves=""
        for (r=1;r<=4;r++)
            for (c=1;c<=4;c++) board[r,c]=substr(rows[r],c,1)+0
        for (c=1;c<=4;c++)
            if (int(mask/(2^(c-1)))%2) press(1,c)
        for (r=2;r<=4;r++)
            for (c=1;c<=4;c++)
                if (board[r-1,c]) press(r,c)
        off=1
        for (c=1;c<=4;c++) if (board[4,c]) off=0
        if (off && count<best) { best=count; best_moves=moves }
    }
    if (best==17) print "NO SOLUTION"
    else print best best_moves
}
