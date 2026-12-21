from itertools import product
weights=(2,5,9,14,23)
best=None
for signs in product((-1,0,1),repeat=len(weights)):
    if sum(a*w for a,w in zip(signs,weights))!=29:continue
    n=sum(a!=0 for a in signs)
    if best is None or n<best[0]:best=n,signs
print(best[0],*best[1]) if best else print("NO SOLUTION")
