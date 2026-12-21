#include <stdio.h>

enum { N=12 };
static const int weight[N]={6,4,8,5,3,7,2,9,4,6,5,3};
static const int value[N]={13,8,18,11,6,17,4,20,10,14,12,7};
static const unsigned priority=(1u<<2)|(1u<<5)|(1u<<7);
static const unsigned chilled=(1u<<1)|(1u<<4)|(1u<<6)|(1u<<11);

int main(void) {
    unsigned best_mask=0;
    int best_value=-1,best_weight=0;
    for (unsigned mask=0;mask<(1u<<N);++mask) {
        if (!(mask&priority) || !(mask&chilled)) continue;
        int w=0,v=0,count=0;
        for(int i=0;i<N;++i) {
            if(mask&(1u<<i)) { w+=weight[i]; v+=value[i]; ++count; }
        }
        if(count==4 && w<=20 && v>best_value) {
            best_value=v;
            best_weight=w;
            best_mask=mask;
        }
    }
    if(best_value<0) { puts("NO SOLUTION"); return 0; }
    printf("%d %d",best_value,best_weight);
    for(int i=0;i<N;++i) if(best_mask&(1u<<i)) printf(" %c",'A'+i);
    putchar('\n');
    return 0;
}
