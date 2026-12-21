# A 4-by-4 board with cells (2,2) and (2,3) blocked.
def tile(mask):
    if mask == 0xffff:
        return 1
    i=next(i for i in range(16) if not mask&(1<<i))
    total=0
    for j in ([i+1] if i%4<3 else [])+([i+4] if i<12 else []):
        if not mask&(1<<j):
            total+=tile(mask|(1<<i)|(1<<j))
    return total
print(tile((1<<5)|(1<<6)))
