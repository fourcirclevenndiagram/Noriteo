# Mirror Lab: 뒤집는 거울 수를 0개부터 늘려서 두 수정과 목표 출구를 모두 만족하는 최소 조합을 구한다.
from itertools import combinations

# Both coordinates are zero-based. Directions are right, down, left, up.
mirrors = [(0,6), (1,0), (1,1), (2,2), (2,5), (3,1),
           (3,5), (4,1), (4,2), (4,6), (5,6), (6,2)]
# zip으로 좌표와 방향 배열을 결합해서 좌표별 초기 거울 기울기 딕셔너리를 만든다.
initial = dict(zip(mirrors, [1,1,1,1,0,0,1,0,1,1,1,1]))
crystals = {(2,4), (6,4)}
delta = [(0,1), (1,0), (0,-1), (-1,0)]

# flips는 뒤집을 거울 좌표의 집합이다. 빛의 좌표와 방향을 함께 기억해 순환을 판별한다.
def reaches(flips):
    y = x = d = 0
    visited, lit = set(), set()
    while 0 <= y < 7 and 0 <= x < 7:
        # 동일 상태 재방문은 같은 궤적이 반복됨을 뜻한다.
        if (y,x,d) in visited:
            return False
        visited.add((y,x,d))
        pos = y,x
        # 통과한 수정 좌표를 집합에 넣는다. 방향은 거울의 기울기 및 반전 여부를 XOR로 계산한다.
        if pos in crystals:
            lit.add(pos)
        if pos in initial:
            backslash = initial[pos] ^ (pos in flips)
            d ^= 1 if backslash else 3
        # 현재 방향의 행·열 증분을 읽어서 광선을 한 칸 이동시킨다.
        dy,dx = delta[d]
        y,x = y+dy, x+dx
    return (y,x) == (6,7) and lit == crystals

# combinations는 거울 n개의 조합을 중복 없이 만든다. 작은 n부터 검사하므로 첫 성공이 최소다.
for n in range(len(mirrors)+1):
    for ids in combinations(range(12), n):
        if reaches({mirrors[i] for i in ids}):
            print(n, *(i+1 for i in ids))
            raise SystemExit
print("NO SOLUTION")
