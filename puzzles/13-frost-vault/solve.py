"""Breadth-first search over resting squares and collected gems."""
from collections import deque

floor = [
    "#########", "#S..#..##", "###...c##",
    "#....a#.#", "##......#", "##.b.#.##",
    "##......#", "##.#...G#", "#########",
]
directions = [(0, 1, "R"), (1, 0, "D"), (0, -1, "L"), (-1, 0, "U")]

def slide(state, dy, dx):
    y, x, gems = state
    while floor[y + dy][x + dx] != "#":
        y, x = y + dy, x + dx
        cell = floor[y][x]
        if cell in "abc":
            gems |= 1 << "abc".index(cell)
    return y, x, gems

def solve():
    start = (1, 1, 0)
    queue = deque([(start, "")])
    seen = {start}
    while queue:
        state, path = queue.popleft()
        y, x, gems = state
        if floor[y][x] == "G" and gems == 7:
            return f"{len(path)} {path}"
        for dy, dx, letter in directions:
            nxt = slide(state, dy, dx)
            if nxt not in seen:
                seen.add(nxt)
                queue.append((nxt, path + letter))
    return "NO SOLUTION"

if __name__ == "__main__":
    print(solve())
