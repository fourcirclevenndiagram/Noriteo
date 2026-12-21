# POSIX AWK: use a FIFO queue and store each visited tile's path.
BEGIN {
    h=split("########### #S..#....G# #.#.#.###.# #.#...#...# #.###.#.#.# #.....#.#.# ###.###.#.# #.........# ###########", maze, " ")
    w=length(maze[1])
    dr[1]=-1; dc[1]=0; direction[1]="U"
    dr[2]=0; dc[2]=1; direction[2]="R"
    dr[3]=1; dc[3]=0; direction[3]="D"
    dr[4]=0; dc[4]=-1; direction[4]="L"
    for (r=0;r<h;r++)
        for (c=0;c<w;c++)
            if (substr(maze[r+1],c+1,1)=="S") start=r*w+c
    head=0; tail=1; q[0]=start; seen[start]=1; path[start]=""
    while (head<tail) {
        u=q[head++]; r=int(u/w); c=u%w
        if (substr(maze[r+1],c+1,1)=="G") {
            print length(path[u]), path[u]
            exit
        }
        for (k=1;k<=4;k++) {
            y=r+dr[k]; x=c+dc[k]
            if (y<0 || y>=h || x<0 || x>=w || substr(maze[y+1],x+1,1)=="#") continue
            v=y*w+x
            if (v in seen) continue
            seen[v]=1
            path[v]=path[u] direction[k]
            q[tail++]=v
        }
    }
    print "NO PATH"
}
