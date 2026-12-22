// [미니 스도쿠] 0인 빈 칸을 1~4로 채우면서 가로·세로·2×2 구역의 중복을 검사하는 백트래킹 풀이.
#include <stdio.h>
// 보드를 4×4 대신 길이 16의 배열로 펼친다. 행×4+열로 칸 번호를 표현한다.
static int board[16]={1,2,0,4,0,4,1,0,0,1,4,0,4,0,0,1};
// legal은 i번 칸에 n을 놓을 수 있는지 검사한다.
static int legal(int i,int n){
    int r=i/4,c=i%4;
    for(int j=0;j<4;j++){
        // r/2와 c/2는 정수 나눗셈으로 해당 2×2 구역을 선택한다. j/2와 j%2는 구역 내부의 행·열 오프셋이다.
        int box=(r/2*2+j/2)*4+c/2*2+j%2;
        // j를 0~3으로 바꾸면서 현재 행, 열, 구역에 같은 숫자가 하나라도 있는지 동시에 검사한다.
        if(board[4*r+j]==n||board[j*4+c]==n||board[box]==n)return 0;
    }
    return 1;
}
// search는 이미 채워진 칸들을 건너뛰고 다음 빈 칸부터 재귀 탐색한다.
static void search(int i){
    while(i<16&&board[i])i++;
    // 끝까지 채우면 해를 찾아낸 것이다. 네 숫자마다 공백을 넣어 행 단위로 출력한다.
    if(i==16){
        for(int j=0;j<16;j++){
            if(j&&j%4==0)putchar(' ');
            printf("%d",board[j]);
        }
        puts("");return;
    }
    // 가능한 숫자 1~4를 시도하고, 하위 탐색 후 0으로 복구하는 것이 백트래킹의 핵심이다.
    for(int n=1;n<=4;n++)if(legal(i,n)){
        board[i]=n;search(i+1);board[i]=0;
    }
}
// 첫 칸부터 재귀 탐색을 시작하며 성공한 모든 해를 출력한다.
int main(void){search(0);return 0;}
