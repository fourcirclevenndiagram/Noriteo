# 숨은 모자이크: 행 단서에 맞는 배치의 곱집합을 만든 후 열 단서를 검사하는 완전 탐색이다.
from itertools import product
row_lengths=(3,2,3,2,3)
columns=((1,),(3,1),(1,1,1),(1,3),(1,))
# 각 열 데이터를 문자열로 바꾸고 0으로 분리한다. 빈 문자열은 제거하여 연속된 1의 길이만 튜플에 남긴다.
def clue(seq):
    return tuple(len(s) for s in "".join(map(str,seq)).split("0") if s)
# 각 행의 가능한 경우는 시작 위치 i 앞의 0, 길이 n만큼의 1, 남은 0을 이어 붙인 튜플이다.
options=[[(0,)*i+(1,)*n+(0,)*(5-n-i) for i in range(6-n)] for n in row_lengths]
# *로 행별 후보 리스트를 펼치면 product가 모든 행 조합을 하나씩 반환한다.
for rows in product(*options):
    # zip(*rows)는 행렬을 전치한다. 열별 단서 튜플이 주어진 단서와 완전히 동일한 배치만 출력한다.
    if tuple(clue(col) for col in zip(*rows))==columns:
        print(" ".join("".join(map(str,row)) for row in rows))
