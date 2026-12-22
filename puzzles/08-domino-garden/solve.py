# A 4-by-4 board with cells (2,2) and (2,3) blocked.
# mask의 비트 i가 1이면 칸 i는 이미 사용 중이다. 함수는 현재 상태에서 가능한 덮기 수를 반환한다.
def tile(mask):
    # 0xffff는 16개의 1비트이다. 더 덮을 칸이 없으면 하나의 해로 센다.
    if mask == 0xffff:
        return 1
    # 제너레이터에서 최초 빈 칸을 찾는다. 반드시 이 칸을 덮으므로 도미노 배치 순서가 중복되지 않는다.
    i=next(i for i in range(16) if not mask&(1<<i))
    total=0
    # 조건부 리스트를 연결해 같은 행의 오른쪽 칸과 다음 행의 아래 칸만 후보로 만든다.
    for j in ([i+1] if i%4<3 else [])+([i+4] if i<12 else []):
        # 두 칸을 OR로 점유시키고 그 상태의 경우의 수를 더한다. 정수는 불변 객체라 별도 복원이 없다.
        if not mask&(1<<j):
            total+=tile(mask|(1<<i)|(1<<j))
    return total
# 둘째 행 가운데 두 칸(0부터 세면 5, 6)을 장애물로 표시한다.
print(tile((1<<5)|(1<<6)))
