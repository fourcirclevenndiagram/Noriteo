# 양팔 저울: 각 추의 세 가지 배치를 모두 열거하며 무게 차이 29를 만족하는 최소 개수 해를 찾는다.
from itertools import product
weights=(2,5,9,14,23)
best=None
# product의 repeat는 (-1,0,1)의 5중 데카르트 곱을 생성하므로 총 243가지다.
for signs in product((-1,0,1),repeat=len(weights)):
    # zip으로 선택한 부호와 추 무게를 짝지어 곱의 합을 계산한다. 29가 아니면 즉시 제외한다.
    if sum(a*w for a,w in zip(signs,weights))!=29:continue
    # 파이썬 bool의 True/False를 1/0으로 더하면 사용한 추의 총개수가 된다.
    n=sum(a!=0 for a in signs)
    # 이전 해가 없거나 더 적은 추로 목표를 달성한 경우 (개수, 부호 튜플)을 저장한다.
    if best is None or n<best[0]:best=n,signs
# *는 튜플 원소를 print의 각각의 인수로 펼쳐 출력하며, 해가 없는 경우는 별도 처리한다.
print(best[0],*best[1]) if best else print("NO SOLUTION")
