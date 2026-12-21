# Empty cells are represented by zero. Search row-major order.
board = [1,2,0,4, 0,4,1,0, 0,1,4,0, 4,0,0,1]
def search(b):
    if 0 not in b:
        print(" ".join("".join(map(str,b[i:i+4])) for i in range(0,16,4)))
        return
    i=b.index(0); r,c=divmod(i,4)
    used=set(b[4*r:4*r+4]+b[c::4])
    used.update(b[(r//2*2+y)*4+c//2*2+x] for y in range(2) for x in range(2))
    for n in range(1,5):
        if n not in used:
            b[i]=n; search(b); b[i]=0
if __name__ == "__main__":
    search(board)
