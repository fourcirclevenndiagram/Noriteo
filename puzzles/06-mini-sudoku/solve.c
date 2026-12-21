#include <stdio.h>
static int board[16]={1,2,0,4,0,4,1,0,0,1,4,0,4,0,0,1};
static int legal(int i,int n){
    int r=i/4,c=i%4;
    for(int j=0;j<4;j++){
        int box=(r/2*2+j/2)*4+c/2*2+j%2;
        if(board[4*r+j]==n||board[j*4+c]==n||board[box]==n)return 0;
    }
    return 1;
}
static void search(int i){
    while(i<16&&board[i])i++;
    if(i==16){
        for(int j=0;j<16;j++){
            if(j&&j%4==0)putchar(' ');
            printf("%d",board[j]);
        }
        puts("");return;
    }
    for(int n=1;n<=4;n++)if(legal(i,n)){
        board[i]=n;search(i+1);board[i]=0;
    }
}
int main(void){search(0);return 0;}
