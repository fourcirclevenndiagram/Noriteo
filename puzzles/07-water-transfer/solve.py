from collections import deque
cap=(10,7,3)
start=(10,0,0); goal=(5,5,0)
q=deque([(start,[])])
seen={start}
while q:
    s,path=q.popleft()
    if s==goal:
        print(len(path),*path);break
    for i in range(3):
        for j in range(3):
            if i==j:continue
            amount=min(s[i],cap[j]-s[j])
            if amount<=0:continue
            a=list(s);a[i]-=amount;a[j]+=amount;t=tuple(a)
            if t not in seen:
                seen.add(t);q.append((t,path+["ABC"[i]+"ABC"[j]]))
else:
    print("NO SOLUTION")
