board = ("S.....", "..#1..", ".2....", "...#..", "...3..", "G4....")
steps = [(0,1,"R"), (1,0,"D"), (0,-1,"L"), (-1,0,"U")]
size = sum(cell != "#" for row in board for cell in row)
seen = {(0,0)}
best = (size, "")

def walk(r,c,gate,path,turns):
    global best
    if turns >= best[0]:
        return
    if board[r][c] == "G":
        if len(seen) == size and gate == 5:
            best = turns,path
        return
    for dy,dx,d in steps:
        y,x = r+dy,c+dx
        if not (0<=y<6 and 0<=x<6) or (y,x) in seen:
            continue
        cell = board[y][x]
        if cell == "#" or (cell.isdigit() and int(cell) != gate):
            continue
        seen.add((y,x))
        walk(y,x,gate+cell.isdigit(),path+d,turns+int(bool(path) and path[-1]!=d))
        seen.remove((y,x))

walk(0,0,1,"",0)
print(*best) if best[1] else print("NO SOLUTION")
