# [마블 도착 순위] permutations로 여섯 선수의 순열 720개를 생성하고 단서를 만족하는 순위만 찾는다.
from itertools import permutations

def matches(order):
    # 각 선수의 위치를 order.index로 구한다. 제너레이터 표현식의 여섯 값을 변수 a~f로 언패킹한다.
    a,b,c,d,e,f = (order.index(label) for label in "ABCDEF")
    # c==a+2는 C가 A보다 두 자리 뒤, d==f-1은 D가 F 바로 앞, a!=0은 A가 첫 순위가 아님을 뜻한다.
    return (c == a+2 and b<e and d==f-1 and a!=0
            and b<d and e<c and f>c)

# 이 파일을 직접 실행할 때 전체 순열을 순회한다. 각 후보는 먼저 matches로 확인한다.
if __name__ == "__main__":
    for order in permutations("ABCDEF"):
        if matches(order):
            # permutations가 반환하는 문자 튜플을 join으로 이어 붙여 한 줄짜리 순위 문자열로 출력한다.
            print("".join(order))
