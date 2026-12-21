#include <stdio.h>
#include <string.h>
enum{STATES=11*8*4};
typedef struct{int s[3],parent,depth;char move[3];} Node;
static Node q[STATES];
static int seen[STATES];
static int key(int *s){return (s[0]*8+s[1])*4+s[2];}
int main(void){
    int cap[]={10,7,3},head=0,tail=1;
    q[0]=(Node){{10,0,0},-1,0,""};seen[key(q[0].s)]=1;
    while(head<tail){
        int u=head++;Node a=q[u];
        if(a.s[0]==5&&a.s[1]==5&&a.s[2]==0){
            int chain[STATES],n=0;printf("%d",a.depth);
            for(int k=u;q[k].parent>=0;k=q[k].parent)chain[n++]=k;
            while(n)printf(" %s",q[chain[--n]].move);
            puts("");return 0;
        }
        for(int i=0;i<3;i++)for(int j=0;j<3;j++){
            if(i==j)continue;
            int room=cap[j]-a.s[j];
            int amt=a.s[i]<room?a.s[i]:room;if(!amt)continue;
            Node b=a;b.s[i]-=amt;b.s[j]+=amt;
            int k=key(b.s);if(seen[k])continue;seen[k]=1;
            b.parent=u;b.depth=a.depth+1;
            b.move[0]='A'+i;b.move[1]='A'+j;b.move[2]=0;q[tail++]=b;
        }
    }
    puts("NO SOLUTION");return 0;
}
