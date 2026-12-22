// 도미노 정원: 16비트 점유 마스크를 사용해 가능한 완전 덮기 배치를 모두 센다.
#include <stdio.h>
// mask의 i번째 비트가 1이면 칸 i가 장애물이거나 이미 도미노로 덮였다는 뜻이다.
static int count(unsigned mask){
    // 65535(0xFFFF)는 16비트가 모두 1인 값이다. 완성된 배치 하나를 반환한다.
    if(mask==65535u)return 1;
    // 가장 작은 빈 칸을 선택해 같은 도미노 배치를 서로 다른 순서로 중복 계산하지 않는다.
    int i=0;while(mask&(1u<<i))i++;
    int total=0;
    // 가로 후보: 오른쪽 칸이 같은 행 안이고 비어 있을 때 두 비트를 OR하여 재귀 호출한다.
    if(i%4<3&&!(mask&(1u<<(i+1))))total+=count(mask|(1u<<i)|(1u<<(i+1)));
    // 세로 후보: 아래 칸이 존재하고 비어 있을 때 두 비트를 OR한다. mask는 값 복사라 복원 불필요.
    if(i<12&&!(mask&(1u<<(i+4))))total+=count(mask|(1u<<i)|(1u<<(i+4)));
    return total;
}
// 5, 6번 칸을 막은 상태로 탐색할 때의 완전 덮기 경우의 수를 출력한다.
int main(void){printf("%d\n",count((1u<<5)|(1u<<6)));return 0;}
