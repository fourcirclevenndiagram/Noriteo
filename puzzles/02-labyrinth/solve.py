# [미로] 너비 우선 탐색(BFS)으로 가장 짧은 이동 순서를 구한다. deque는 양 끝 삽입·삭제에 효율적이다.
from collections import deque

# 문자열 튜플로 벽(#), 출발(S), 목표(G), 빈 통로(.)를 표현한다.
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
# 각 튜플의 앞 두 원소는 행·열의 변화량이고 마지막은 이동 문자이다.
DIRS = [(-1, 0, "U"), (0, 1, "R"), (1, 0, "D"), (0, -1, "L")]

def solve(maze):
    # 중첩 제너레이터 표현식과 next를 이용해 출발점 좌표를 찾는다.
    start = next((r,c) for r,row in enumerate(maze)
                 for c,ch in enumerate(row) if ch == "S")
    # 큐 항목은 (현재 좌표, 이동 문자열)이고 seen 집합은 방문했던 좌표를 저장한다.
    queue = deque([(start, "")])
    seen = {start}
    while queue:
        # popleft()는 FIFO 큐의 맨 앞을 제거한다. 같은 깊이의 상태부터 탐색하므로 첫 목표가 최단이다.
        (r,c), path = queue.popleft()
        if maze[r][c] == "G":
            return path
        # 네 방향을 순회하며 범위, 벽, 방문 여부를 하나씩 검사한다. and의 단축 평가로 범위 밖 접근을 피한다.
        for dr,dc,d in DIRS:
            y,x = r+dr,c+dc
            if (0 <= y < len(maze) and 0 <= x < len(maze[y])
                    and maze[y][x] != "#" and (y,x) not in seen):
                # 길을 발견하자마자 방문 표시하고, 방향 문자를 추가한 새 경로를 큐에 넣는다.
                seen.add((y,x))
                queue.append(((y,x), path+d))
    return None

# 직접 실행할 때만 함수 결과를 길이와 경로로 출력한다.
if __name__ == "__main__":
    path = solve(MAZE)
    print("NO PATH" if path is None else f"{len(path)} {path}")
