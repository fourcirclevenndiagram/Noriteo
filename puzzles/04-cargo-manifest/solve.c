// [화물 적재] 12비트 마스크로 화물의 모든 부분집합을 순회하고 4개 선택·무게 제한·필수 종류 조건을 검증한다.
#include <stdio.h>

enum { N=12 };
// weight와 value의 같은 인덱스는 같은 화물이다. priority, chilled는 각 필수 종류에 해당하는 비트만 켠 마스크다.
static const int weight[N]={6,4,8,5,3,7,2,9,4,6,5,3};
static const int value[N]={13,8,18,11,6,17,4,20,10,14,12,7};
static const unsigned priority=(1u<<2)|(1u<<5)|(1u<<7);
static const unsigned chilled=(1u<<1)|(1u<<4)|(1u<<6)|(1u<<11);

int main(void) {
    unsigned best_mask=0;
    int best_value=-1,best_weight=0;
    // 각 화물은 선택 또는 미선택이므로 전체 2^12개 조합을 검사한다.
    for (unsigned mask=0;mask<(1u<<N);++mask) {
        // 비트 AND의 결과가 0이면 해당 종류의 화물이 하나도 포함되지 않았다는 뜻이다.
        if (!(mask&priority) || !(mask&chilled)) continue;
        int w=0,v=0,count=0;
        // 마스크에서 켜진 화물의 무게, 가치와 개수를 누적한다.
        for(int i=0;i<N;++i) {
            if(mask&(1u<<i)) { w+=weight[i]; v+=value[i]; ++count; }
        }
        // 4개이며 무게가 20 이하인 가능한 선택 중 최고 가치만 저장한다.
        if(count==4 && w<=20 && v>best_value) {
            best_value=v;
            best_weight=w;
            best_mask=mask;
        }
    }
    // 유효한 조합이 없는 경우를 먼저 처리한다. 이후 선택한 비트 번호에 A를 더해 화물명을 출력한다.
    if(best_value<0) { puts("NO SOLUTION"); return 0; }
    printf("%d %d",best_value,best_weight);
    for(int i=0;i<N;++i) if(best_mask&(1u<<i)) printf(" %c",'A'+i);
    putchar('\n');
    return 0;
}
