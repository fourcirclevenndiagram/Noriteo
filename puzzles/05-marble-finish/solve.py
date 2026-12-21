from itertools import permutations

def matches(order):
    a,b,c,d,e,f = (order.index(label) for label in "ABCDEF")
    return (c == a+2 and b<e and d==f-1 and a!=0
            and b<d and e<c and f>c)

if __name__ == "__main__":
    for order in permutations("ABCDEF"):
        if matches(order):
            print("".join(order))
