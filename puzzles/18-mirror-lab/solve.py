from itertools import combinations

# Both coordinates are zero-based. Directions are right, down, left, up.
mirrors = [(0,6), (1,0), (1,1), (2,2), (2,5), (3,1),
           (3,5), (4,1), (4,2), (4,6), (5,6), (6,2)]
initial = dict(zip(mirrors, [1,1,1,1,0,0,1,0,1,1,1,1]))
crystals = {(2,4), (6,4)}
delta = [(0,1), (1,0), (0,-1), (-1,0)]

def reaches(flips):
    y = x = d = 0
    visited, lit = set(), set()
    while 0 <= y < 7 and 0 <= x < 7:
        if (y,x,d) in visited:
            return False
        visited.add((y,x,d))
        pos = y,x
        if pos in crystals:
            lit.add(pos)
        if pos in initial:
            backslash = initial[pos] ^ (pos in flips)
            d ^= 1 if backslash else 3
        dy,dx = delta[d]
        y,x = y+dy, x+dx
    return (y,x) == (6,7) and lit == crystals

for n in range(len(mirrors)+1):
    for ids in combinations(range(12), n):
        if reaches({mirrors[i] for i in ids}):
            print(n, *(i+1 for i in ids))
            raise SystemExit
print("NO SOLUTION")
