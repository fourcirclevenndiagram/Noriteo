from collections import deque

start = (-2, 3, -5, 6, 4, -1)
target = (1, 2, 3, 4, 5, 6)

def shortest():
    queue = deque([(start, "")])
    seen = {start}
    while queue:
        state, path = queue.popleft()
        if state == target:
            return f"{len(path)} {path}"
        for k in range(2, len(state)+1):
            nxt = tuple(-v for v in reversed(state[:k])) + state[k:]
            if nxt not in seen:
                seen.add(nxt)
                queue.append((nxt, path + str(k)))
    return "NO SOLUTION"

print(shortest())
