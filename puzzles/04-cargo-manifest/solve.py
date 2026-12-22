# [화물 적재] itertools.combinations로 정확히 4개를 선택하는 조합만 생성한다. 12개이므로 495가지다.
from itertools import combinations

# 무게와 가치는 동일 인덱스의 화물을 나타낸다. 두 집합은 각각 우선 화물과 냉장 화물의 번호를 가진다.
WEIGHT = [6,4,8,5,3,7,2,9,4,6,5,3]
VALUE = [13,8,18,11,6,17,4,20,10,14,12,7]
PRIORITY = {2,5,7}
CHILLED = {1,4,6,11}

def solve():
    best = None
    # combinations는 순서만 달라지는 같은 선택을 반복하지 않으며, 같은 화물을 중복해서 뽑지 않는다.
    for ids in combinations(range(len(WEIGHT)),4):
        # sum은 선택한 인덱스에 대응하는 무게를 계산한다. intersection은 두 집합의 교집합을 만든다.
        w = sum(WEIGHT[i] for i in ids)
        # 무게가 제한을 넘거나 필수 종류와의 교집합이 하나라도 비어 있으면 제외한다.
        if w > 20 or not PRIORITY.intersection(ids) or not CHILLED.intersection(ids):
            continue
        # 가능한 조합의 가치 합을 구하고 최고 가치보다 높을 때만 (가치, 무게, 인덱스 목록) 튜플을 저장한다.
        value = sum(VALUE[i] for i in ids)
        if best is None or value > best[0]:
            best = value,w,ids
    return best

if __name__ == "__main__":
    result = solve()
    if result is None:
        print("NO SOLUTION")
    else:
        # 튜플 구조 분해로 결과를 변수에 담는다. chr과 * 언패킹을 써서 인덱스를 A~L의 이름으로 변환해 출력한다.
        value,weight,ids=result
        print(value,weight,*(chr(65+i) for i in ids))
