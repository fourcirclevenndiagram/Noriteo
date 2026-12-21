from itertools import combinations

WEIGHT = [6,4,8,5,3,7,2,9,4,6,5,3]
VALUE = [13,8,18,11,6,17,4,20,10,14,12,7]
PRIORITY = {2,5,7}
CHILLED = {1,4,6,11}

def solve():
    best = None
    for ids in combinations(range(len(WEIGHT)),4):
        w = sum(WEIGHT[i] for i in ids)
        if w > 20 or not PRIORITY.intersection(ids) or not CHILLED.intersection(ids):
            continue
        value = sum(VALUE[i] for i in ids)
        if best is None or value > best[0]:
            best = value,w,ids
    return best

if __name__ == "__main__":
    result = solve()
    if result is None:
        print("NO SOLUTION")
    else:
        value,weight,ids=result
        print(value,weight,*(chr(65+i) for i in ids))
