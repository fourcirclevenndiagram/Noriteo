# [시계 금고] itertools.permutations를 이용해 서로 다른 다섯 숫자를 선택하고 순서를 부여한다.
from itertools import permutations

# solve는 정답을 즉시 리스트에 모으지 않고 yield로 하나씩 내보내는 제너레이터 함수다.
def solve():
    """Build every possible code from distinct digits."""
    # 0~9에서 중복 없이 순서 있는 다섯 숫자를 뽑는다. 총 10P5 후보를 생성한다.
    for a, b, c, d, e in permutations(range(10), 5):
        # 첫 자리가 0이면 다섯 자리 정수가 아니며, 합계 23이 아니어도 제외한다.
        if a == 0 or a+b+c+d+e != 23:
            continue
        # 단서에 나온 세 관계식이 동시에 성립하는지 검사한다.
        if not (a == 2*e and b == d+3 and c == a-d):
            continue
        # 각 자리의 값에 자릿수 가중치를 곱해 정수 비밀번호를 조립한다.
        code = 10000*a + 1000*b + 100*c + 10*d + e
        # 나머지가 0이면 17의 배수이므로 yield로 정답을 전달한다.
        if code % 17 == 0:
            yield code

# 이 파일을 직접 실행한 경우에만 탐색 결과를 출력한다. 모듈로 import하면 출력하지 않는다.
if __name__ == "__main__":
    for answer in solve():
        print(answer)
