#include <stdio.h>

static int pos[6];
static char order[7];

// Each racer receives one position. When a full ranking is built,
// evaluate the clues against the position lookup table.
static void search(int step,unsigned used) {
    if(step==6) {
        int a=pos[0],b=pos[1],c=pos[2],d=pos[3],e=pos[4],f=pos[5];
        if(c==a+2 && b<e && d+1==f && a!=0 &&
           b<d && e<c && f>c) puts(order);
        return;
    }
    for(int i=0;i<6;++i) {
        unsigned bit=1u<<i;
        if(used&bit) continue;
        if(step==0 && i==0) continue;  // A cannot be first.
        order[step]='A'+i;
        pos[i]=step;
        search(step+1,used|bit);
    }
}

int main(void) {
    order[6]='\0';
    search(0,0);
    return 0;
}
