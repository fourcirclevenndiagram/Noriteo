# Ember Stack: deque를 이용한 BFS로 접두 뒤집기의 최소 횟수와 순서를 구한다.
from collections import deque

# 튜플은 변경 불가능하고 해시 가능하므로 set의 방문 키로 바로 쓸 수 있다.
start = (-2, 3, -5, 6, 4, -1)
target = (1, 2, 3, 4, 5, 6)

def shortest():
    # (현재 상태, 뒤집기 길이 문자열)을 FIFO 큐에 넣는다.
    queue = deque([(start, "")])
    seen = {start}
    while queue:
        # popleft()는 맨 앞 상태를 효율적으로 꺼낸다. 목표에 최초 도달한 경로가 최단이다.
        state, path = queue.popleft()
        if state == target:
            return f"{len(path)} {path}"
        for k in range(2, len(state)+1):
            # state[:k]를 잘라 역순·부호 반전한 튜플과 나머지를 이어 새 상태를 만든다.
            nxt = tuple(-v for v in reversed(state[:k])) + state[k:]
            # 방문 집합에 없는 상태만 등록해 같은 상태의 중복 탐색을 피한다.
            if nxt not in seen:
                seen.add(nxt)
                queue.append((nxt, path + str(k)))
    return "NO SOLUTION"

print(shortest())
