# [미니 스도쿠] 현재 빈 칸에 허용되는 숫자만 배치하는 재귀 백트래킹으로 해를 찾는다.
# Empty cells are represented by zero. Search row-major order.
board = [1,2,0,4, 0,4,1,0, 0,1,4,0, 4,0,0,1]
def search(b):
    # 더 이상 0이 없으면 완성된 보드다. 네 칸씩 잘라 각 행을 문자열로 변환하고 출력한다.
    if 0 not in b:
        print(" ".join("".join(map(str,b[i:i+4])) for i in range(0,16,4)))
        return
    # index(0)으로 첫 빈 칸을 찾고 divmod(i,4)로 행과 열을 동시에 계산한다.
    i=b.index(0); r,c=divmod(i,4)
    # 행 슬라이스와 열을 4칸 간격으로 읽는 확장 슬라이스를 합쳐 이미 사용된 숫자의 집합을 만든다.
    used=set(b[4*r:4*r+4]+b[c::4])
    # 정수 나눗셈(//)으로 2×2 구역의 시작 좌표를 구해, 해당 구역에서 사용된 숫자도 집합에 추가한다.
    used.update(b[(r//2*2+y)*4+c//2*2+x] for y in range(2) for x in range(2))
    # 1~4 중 사용되지 않은 숫자만 현재 칸에 넣을 수 있다.
    for n in range(1,5):
        if n not in used:
            # 보드에 숫자를 넣고 재귀 호출한 후 0으로 되돌려 다른 가지도 탐색한다.
            b[i]=n; search(b); b[i]=0
if __name__ == "__main__":
    search(board)
