#include <stdio.h>
#include <string.h>
static const int lengths[]={3,2,3,2,3};
static const char *cols[]={"1","31","111","13","1"};
static unsigned rows[5];
static int valid(void){
    for(int c=0;c<5;c++){
        char got[6];int k=0,run=0;
        for(int r=0;r<=5;r++){
            if(r<5&&(rows[r]&(1u<<c)))run++;
            else if(run){got[k++]='0'+run;run=0;}
        }
        got[k]=0;if(strcmp(got,cols[c]))return 0;
    }
    return 1;
}
static void search(int r){
    if(r==5){
        if(valid()){
            for(int y=0;y<5;y++){if(y)putchar(' ');for(int x=0;x<5;x++)putchar('0'+((rows[y]>>x)&1u));}
            puts("");
        }
        return;
    }
    for(int s=0;s<=5-lengths[r];s++){
        rows[r]=((1u<<lengths[r])-1u)<<s;search(r+1);
    }
}
int main(void){search(0);return 0;}
