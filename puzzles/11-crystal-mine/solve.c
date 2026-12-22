// 수정 광산: 오른쪽/아래로만 이동하는 5×5 격자에서 수정 합이 최대인 경로를 동적 계획법(DP)으로 찾는다.
#include <stdio.h>
#include <string.h>
static const int grid[5][5]={{4,8,1,3,5},{3,2,9,2,4},{7,1,6,8,2},{2,5,4,3,9},{6,2,7,1,5}};
// dp[r][c]에는 해당 칸까지의 최대 점수, path에는 그때의 이동 문자열을 저장한다(8번 이동+NUL).
static int dp[5][5];
static char path[5][5][9];
int main(void){
    // 시작점 점수는 자신의 수정 값이며 전역 배열인 path는 0으로 초기화되어 빈 문자열이다.
    dp[0][0]=grid[0][0];
    // 행 우선 순회로 위와 왼쪽 칸이 이미 계산된 상태에서 다음 칸을 처리한다.
    for(int r=0;r<5;r++)for(int c=0;c<5;c++){
        if(!r&&!c)continue;
        // 위 또는 왼쪽 중 점수가 큰 쪽에서 오는 것이 최적이다. 경계와 동점(위 우선)도 처리한다.
        int from_up=r&&(!c||dp[r-1][c]>=dp[r][c-1]);
        int y=r-(from_up?1:0),x=c-(from_up?0:1);
        // 선택된 이전 칸까지의 최적 합에 현재 칸 값을 더한다. 최적 부분 구조를 이용한다.
        dp[r][c]=dp[y][x]+grid[r][c];
        // 이전 경로를 복사한 뒤 위에서 오면 D, 왼쪽에서 오면 R을 붙이고 끝에 NUL을 기록한다.
        strcpy(path[r][c],path[y][x]);
        size_t len=strlen(path[r][c]);path[r][c][len]=from_up?'D':'R';path[r][c][len+1]=0;
    }
    // 마지막 칸까지의 누적 최대 수정 수와 그때의 경로를 출력한다.
    printf("%d %s\n",dp[4][4],path[4][4]);return 0;
}
