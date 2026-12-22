# POSIX AWK row-chasing solver: only sixteen first-row patterns.
# [전등 끄기] 4×4 전등의 첫 행 누름 패턴 16개만 시도해 모든 전등을 끄는 최소 횟수를 찾는다.
function press(r,c,    i,y,x) {
    # press는 본인 칸과 상하좌우를 반전한다. 1-현재값은 0과 1을 서로 바꾼다.
    board[r,c]=1-board[r,c]
    # 좌표가 패널 밖으로 나가지 않게 확인하고 누른 좌표와 횟수를 누적한다.
    for (i=1;i<=4;i++) {
        y=r+dr[i]; x=c+dc[i]
        if (y>=1 && y<=4 && x>=1 && x<=4) board[y,x]=1-board[y,x]
    }
    # AWK는 공백으로 여러 식을 붙여 문자열을 연결한다.
    moves=moves " " r "," c
    count++
}
BEGIN {
    split("0101 0110 1100 1000", rows, " ")
    dr[1]=-1; dc[1]=0
    dr[2]=1; dc[2]=0
    dr[3]=0; dc[3]=-1
    dr[4]=0; dc[4]=1
    # 최대 16칸을 한 번씩 누르므로 초기 최솟값 17은 아직 해가 없음을 나타내는 값이다.
    best=17
    # 각 mask의 비트는 첫 행의 각 열을 누를지 나타낸다. 모든 시도에서 board와 기록을 초기화한다.
    for (mask=0;mask<16;mask++) {
        count=0; moves=""
        for (r=1;r<=4;r++)
            for (c=1;c<=4;c++) board[r,c]=substr(rows[r],c,1)+0
        # POSIX AWK에서도 동작하도록 2의 거듭제곱으로 나눈 몫과 나머지를 이용해 각 비트를 검사한다.
        for (c=1;c<=4;c++)
            if (int(mask/(2^(c-1)))%2) press(1,c)
        # 앞 행에서 아직 켜진 전등은 바로 아래 칸을 눌러야 꺼진다. 따라서 첫 행 이후의 누름은 자동으로 결정된다.
        for (r=2;r<=4;r++)
            for (c=1;c<=4;c++)
                if (board[r-1,c]) press(r,c)
        # 윗 행을 모두 끈 뒤 마지막 행까지 꺼져 있으면 유효한 해다. 기존 최솟값보다 적을 때만 기록한다.
        off=1
        for (c=1;c<=4;c++) if (board[4,c]) off=0
        if (off && count<best) { best=count; best_moves=moves }
    }
    if (best==17) print "NO SOLUTION"
    else print best best_moves
}
