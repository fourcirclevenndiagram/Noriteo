# POSIX AWK uses an array for occupancy, without nonportable bitwise functions.
# 4×4 정원에서 막힌 두 칸을 제외하고 1×2 도미노로 덮는 경우의 수를 재귀적으로 계산한다.
# AWK 함수 선언에서 여분의 형식 매개변수는 호출 시 생략하면 지역 변수로 사용된다. occupied는 공유 배열이다.
function count(    i,j,total) {
    # 처음으로 비어 있는 칸을 찾는다. 마지막 세미콜론은 빈 반복 몸체이며, i만 증가시킨다.
    for(i=0;i<16 && occupied[i];i++);
    # 16칸이 모두 차면 완성된 배치 하나를 찾았으므로 1을 반환한다.
    if(i==16)return 1
    total=0;occupied[i]=1
    # 오른쪽 칸을 함께 덮는 가로 도미노. i%4가 3이면 행 끝이라 제외한다.
    j=i+1
    if(i%4<3 && !occupied[j]){
        occupied[j]=1;total+=count();occupied[j]=0
    }
    # 아래 칸을 함께 덮는 세로 도미노. 마지막 행에는 놓을 수 없다.
    j=i+4
    if(i<12 && !occupied[j]){
        occupied[j]=1;total+=count();occupied[j]=0
    }
    # 재귀가 끝나면 점유 상태를 되돌린다(백트래킹). 다른 선택과 상태를 섞지 않는다.
    occupied[i]=0
    return total
}
# 행 우선 번호 5와 6(둘째 행의 가운데 두 칸)은 장애물로 미리 표시한다.
BEGIN {occupied[5]=occupied[6]=1;print count()}
