#include <stdio.h>
static int count(unsigned mask){
    if(mask==65535u)return 1;
    int i=0;while(mask&(1u<<i))i++;
    int total=0;
    if(i%4<3&&!(mask&(1u<<(i+1))))total+=count(mask|(1u<<i)|(1u<<(i+1)));
    if(i<12&&!(mask&(1u<<(i+4))))total+=count(mask|(1u<<i)|(1u<<(i+4)));
    return total;
}
int main(void){printf("%d\n",count((1u<<5)|(1u<<6)));return 0;}
