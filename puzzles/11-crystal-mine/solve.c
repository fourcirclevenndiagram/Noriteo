#include <stdio.h>
#include <string.h>
static const int grid[5][5]={{4,8,1,3,5},{3,2,9,2,4},{7,1,6,8,2},{2,5,4,3,9},{6,2,7,1,5}};
static int dp[5][5];
static char path[5][5][9];
int main(void){
    dp[0][0]=grid[0][0];
    for(int r=0;r<5;r++)for(int c=0;c<5;c++){
        if(!r&&!c)continue;
        int from_up=r&&(!c||dp[r-1][c]>=dp[r][c-1]);
        int y=r-(from_up?1:0),x=c-(from_up?0:1);
        dp[r][c]=dp[y][x]+grid[r][c];
        strcpy(path[r][c],path[y][x]);
        size_t len=strlen(path[r][c]);path[r][c][len]=from_up?'D':'R';path[r][c][len+1]=0;
    }
    printf("%d %s\n",dp[4][4],path[4][4]);return 0;
}
