from collections import deque

MAZE = (
    "###########",
    "#S..#....G#",
    "#.#.#.###.#",
    "#.#...#...#",
    "#.###.#.#.#",
    "#.....#.#.#",
    "###.###.#.#",
    "#.........#",
    "###########",
)
DIRS = [(-1, 0, "U"), (0, 1, "R"), (1, 0, "D"), (0, -1, "L")]

def solve(maze):
    start = next((r,c) for r,row in enumerate(maze)
                 for c,ch in enumerate(row) if ch == "S")
    queue = deque([(start, "")])
    seen = {start}
    while queue:
        (r,c), path = queue.popleft()
        if maze[r][c] == "G":
            return path
        for dr,dc,d in DIRS:
            y,x = r+dr,c+dc
            if (0 <= y < len(maze) and 0 <= x < len(maze[y])
                    and maze[y][x] != "#" and (y,x) not in seen):
                seen.add((y,x))
                queue.append(((y,x), path+d))
    return None

if __name__ == "__main__":
    path = solve(MAZE)
    print("NO PATH" if path is None else f"{len(path)} {path}")
