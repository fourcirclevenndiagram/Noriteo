# [물 옮기기] BFS로 용량 10, 7, 3인 물통의 수량을 (5,5,0)으로 바꾸는 최소 이동을 구한다.
from collections import deque
# 튜플은 내용이 바뀌지 않고 해시 가능하므로 상태를 set의 원소로 저장하기에 편리하다.
cap=(10,7,3)
start=(10,0,0); goal=(5,5,0)
# 큐는 (수량 튜플, 이동 목록)을 가진다. 시작점을 방문 집합에도 넣어 불필요한 재방문을 방지한다.
q=deque([(start,[])])
seen={start}
# popleft로 먼저 들어온 상태부터 처리한다. 한 번의 부음마다 간선 비용이 같으므로 첫 목표가 최단이다.
while q:
    s,path=q.popleft()
    if s==goal:
        print(len(path),*path);break
    # 출발 물통과 목적 물통의 순서 있는 조합을 모두 검사한다. 같은 물통은 건너뛴다.
    for i in range(3):
        for j in range(3):
            if i==j:continue
            # 출발 물통의 현재 양과 목적 물통의 남는 용량 중 최솟값이 실제로 부을 수 있는 양이다.
            amount=min(s[i],cap[j]-s[j])
            if amount<=0:continue
            # 튜플은 불변이므로 리스트로 복사해 수량을 바꾸고 다시 튜플로 만든다. 물의 총량은 유지된다.
            a=list(s);a[i]-=amount;a[j]+=amount;t=tuple(a)
            # 새로운 상태에만 방문 표시를 하고 기존 경로에 이번 이동을 추가해 큐 뒤에 넣는다.
            if t not in seen:
                seen.add(t);q.append((t,path+["ABC"[i]+"ABC"[j]]))
# while의 else 절은 break 없이 반복문이 끝났을 때만 실행되므로 답을 못 찾은 경우를 처리한다.
else:
    print("NO SOLUTION")
