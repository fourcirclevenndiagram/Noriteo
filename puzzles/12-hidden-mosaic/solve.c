// 숨은 모자이크: 각 행의 연속 칠하기 길이와 열의 연속 칠하기 단서가 일치하는 5×5 배치를 탐색한다.
#include <stdio.h>
#include <string.h>
// 행별 칠하기 블록 길이, 각 열에서 위부터 읽는 연속 1의 길이 목록, 각 행을 표현하는 비트 마스크 배열이다.
static const int lengths[]={3,2,3,2,3};
static const char *cols[]={"1","31","111","13","1"};
static unsigned rows[5];
// 모든 행을 배치한 뒤 각 열의 실제 연속 1 길이가 열 단서와 일치하는지 검사한다.
static int valid(void){
    for(int c=0;c<5;c++){
        char got[6];int k=0,run=0;
        // r=5는 보드 밖의 가상 빈 칸이다. 마지막 칸까지 이어진 1의 길이도 빠짐없이 기록한다.
        for(int r=0;r<=5;r++){
            if(r<5&&(rows[r]&(1u<<c)))run++;
            // 0을 만나면 지금까지 이어진 1의 길이를 숫자 문자로 바꿔 저장한다.
            else if(run){got[k++]='0'+run;run=0;}
        }
        // 문자열 끝 NUL을 기록한다. strcmp 반환값이 0이 아니면 단서와 불일치한다.
        got[k]=0;if(strcmp(got,cols[c]))return 0;
    }
    return 1;
}
// 행 단위로 가능한 한 개의 연속된 블록 시작 위치를 모두 재귀적으로 시험한다.
static void search(int r){
    // 다섯 행을 다 배치했을 때 열 단서를 검사하고, 조건을 만족하면 0/1 행을 출력한다.
    if(r==5){
        if(valid()){
            for(int y=0;y<5;y++){if(y)putchar(' ');for(int x=0;x<5;x++)putchar('0'+((rows[y]>>x)&1u));}
            puts("");
        }
        return;
    }
    // 길이 n의 연속 1은 (1<<n)-1로 만들고 시작 열 s만큼 왼쪽 시프트한다.
    for(int s=0;s<=5-lengths[r];s++){
        rows[r]=((1u<<lengths[r])-1u)<<s;search(r+1);
    }
}
int main(void){search(0);return 0;}
