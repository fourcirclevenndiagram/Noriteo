# POSIX AWK: use a FIFO queue and store each visited tile's path.
# [미로] 너비 우선 탐색(BFS)으로 S에서 G까지 최소 이동 횟수와 이동 방향을 구한다. BEGIN은 입력을 읽기 전에 한 번 실행된다.
BEGIN {
    # split은 공백으로 구분된 미로 행을 배열로 만든다. AWK 문자열 위치는 1부터 세지만 좌표는 0부터 관리한다.
    h=split("########### #S..#....G# #.#.#.###.# #.#...#...# #.###.#.#.# #.....#.#.# ###.###.#.# #.........# ###########", maze, " ")
    w=length(maze[1])
    # 행과 열의 변화량, 이동 방향 문자를 같은 인덱스에 대응시킨다.
    dr[1]=-1; dc[1]=0; direction[1]="U"
    dr[2]=0; dc[2]=1; direction[2]="R"
    dr[3]=1; dc[3]=0; direction[3]="D"
    dr[4]=0; dc[4]=-1; direction[4]="L"
    # 시작점의 2차원 좌표를 행×너비+열의 형태로 하나의 정수 키에 저장한다.
    for (r=0;r<h;r++)
        for (c=0;c<w;c++)
            if (substr(maze[r+1],c+1,1)=="S") start=r*w+c
    # q는 선입선출 큐, seen은 방문 집합, path는 시작부터 현재 칸까지의 이동 문자열이다.
    head=0; tail=1; q[0]=start; seen[start]=1; path[start]=""
    while (head<tail) {
        # 큐의 맨 앞 원소를 꺼내고 몫과 나머지로 행·열 좌표를 복원한다. BFS에서 처음 도착한 G의 경로가 최단이다.
        u=q[head++]; r=int(u/w); c=u%w
        if (substr(maze[r+1],c+1,1)=="G") {
            print length(path[u]), path[u]
            exit
        }
        # 상하좌우 네 이웃을 검사한다. 범위 밖, 벽(#), 이미 방문한 칸은 제외한다.
        for (k=1;k<=4;k++) {
            y=r+dr[k]; x=c+dc[k]
            if (y<0 || y>=h || x<0 || x>=w || substr(maze[y+1],x+1,1)=="#") continue
            v=y*w+x
            if (v in seen) continue
            # 큐에 넣는 즉시 방문 표시하여 같은 칸이 중복 등록되는 것을 막고 경로 문자를 이어 붙인다.
            seen[v]=1
            path[v]=path[u] direction[k]
            q[tail++]=v
        }
    }
    # 큐가 빌 때까지 G에 닿지 못했다면 도달할 수 없는 미로다.
    print "NO PATH"
}
