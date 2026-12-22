# Last Patrol: 전체 방문·체크포인트 순서 제약을 지키며 방향 전환을 최소화하는 DFS 백트래킹이다.
board = ("S.....", "..#1..", ".2....", "...#..", "...3..", "G4....")
steps = [(0,1,"R"), (1,0,"D"), (0,-1,"L"), (-1,0,"U")]
# 중첩 제너레이터와 sum으로 #이 아닌 칸 개수를 센다. seen은 시작 위치를 포함하는 방문 좌표 집합이다.
size = sum(cell != "#" for row in board for cell in row)
seen = {(0,0)}
best = (size, "")

# r,c는 현재 위치, gate는 다음 번호, path는 방향 문자열, turns는 회전 수다.
def walk(r,c,gate,path,turns):
    global best
    # 현재 최적 이상이면 뒤에 회전이 더해져도 개선될 수 없으므로 가지치기한다.
    if turns >= best[0]:
        return
    # G에 도달한 경우 전체 칸 및 번호 1~4를 모두 방문했는지 확인한다.
    if board[r][c] == "G":
        if len(seen) == size and gate == 5:
            best = turns,path
        return
    for dy,dx,d in steps:
        y,x = r+dy,c+dx
        # 격자 외부 혹은 방문 칸을 제외하고 벽과 순서가 맞지 않는 숫자도 제외한다.
        if not (0<=y<6 and 0<=x<6) or (y,x) in seen:
            continue
        cell = board[y][x]
        if cell == "#" or (cell.isdigit() and int(cell) != gate):
            continue
        # 방문 표시 후 재귀 호출한다. 숫자 칸이면 gate 증가, 직전과 방향이 다르면 turns 증가.
        seen.add((y,x))
        walk(y,x,gate+cell.isdigit(),path+d,turns+int(bool(path) and path[-1]!=d))
        # 호출 후 방문을 취소하여 다른 분기를 탐색할 수 있게 한다.
        seen.remove((y,x))

walk(0,0,1,"",0)
print(*best) if best[1] else print("NO SOLUTION")
