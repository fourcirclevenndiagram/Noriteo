from itertools import product
row_lengths=(3,2,3,2,3)
columns=((1,),(3,1),(1,1,1),(1,3),(1,))
def clue(seq):
    return tuple(len(s) for s in "".join(map(str,seq)).split("0") if s)
options=[[(0,)*i+(1,)*n+(0,)*(5-n-i) for i in range(6-n)] for n in row_lengths]
for rows in product(*options):
    if tuple(clue(col) for col in zip(*rows))==columns:
        print(" ".join("".join(map(str,row)) for row in rows))
