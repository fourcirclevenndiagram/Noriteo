"""Breadth-first search over resting squares and collected gems."""
# 얼음 금고: 방향 선택 한 번이 벽까지의 미끄러짐이다. 세 보석을 모아 목표에 멈추는 최소 이동 횟수를 구한다.
from collections import deque

floor = [
    "#########", "#S..#..##", "###...c##",
    "#....a#.#", "##......#", "##.b.#.##",
    "##......#", "##.#...G#", "#########",
]
# 좌표 변화량과 경로에 쓸 문자를 짝지어 R,D,L,U 순으로 보관한다.
directions = [(0, 1, "R"), (1, 0, "D"), (0, -1, "L"), (-1, 0, "U")]

# 현재 (행, 열, 보석 마스크)에서 한 방향으로 미끄러졌을 때의 새 상태를 반환한다.
def slide(state, dy, dx):
    y, x, gems = state
    # 벽 앞까지만 이동한다. 중간에 만난 보석마다 해당 비트를 OR한다.
    while floor[y + dy][x + dx] != "#":
        y, x = y + dy, x + dx
        cell = floor[y][x]
        if cell in "abc":
            gems |= 1 << "abc".index(cell)
    return y, x, gems

# 큐에 상태와 경로를 함께 저장하는 너비 우선 탐색(BFS)을 구현한다.
def solve():
    start = (1, 1, 0)
    queue = deque([(start, "")])
    # 동일한 위치라도 보석 보유 여부에 따라 다른 상태다. 튜플을 집합에 넣어 중복 탐색을 막는다.
    seen = {start}
    while queue:
        state, path = queue.popleft()
        y, x, gems = state
        # G에 정지하고 세 비트가 모두 1인 경우에만 성공이다. FIFO 탐색에서 처음 나온 성공은 최소 이동이다.
        if floor[y][x] == "G" and gems == 7:
            return f"{len(path)} {path}"
        for dy, dx, letter in directions:
            nxt = slide(state, dy, dx)
            # 새 상태를 발견할 때 방문 처리하고 큐 끝에 추가한다. 방향 문자 한 개만 경로에 덧붙인다.
            if nxt not in seen:
                seen.add(nxt)
                queue.append((nxt, path + letter))
    return "NO SOLUTION"

# 직접 실행된 파일일 때만 풀이를 호출하고 결과를 출력한다. 모듈로 가져와도 자동 실행되지 않는다.
if __name__ == "__main__":
    print(solve())
