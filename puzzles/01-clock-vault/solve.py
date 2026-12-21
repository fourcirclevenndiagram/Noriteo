from itertools import permutations

def solve():
    """Build every possible code from distinct digits."""
    for a, b, c, d, e in permutations(range(10), 5):
        if a == 0 or a+b+c+d+e != 23:
            continue
        if not (a == 2*e and b == d+3 and c == a-d):
            continue
        code = 10000*a + 1000*b + 100*c + 10*d + e
        if code % 17 == 0:
            yield code

if __name__ == "__main__":
    for answer in solve():
        print(answer)
