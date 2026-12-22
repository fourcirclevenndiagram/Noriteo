// [물 옮기기] 용량 10, 7, 3인 물통으로 5, 5, 0을 만드는 최소 붓기 횟수를 BFS로 계산한다.
#include <stdio.h>
#include <string.h>
// 각 물통의 수량 범위는 각각 0~10, 0~7, 0~3이므로 가능한 수량 조합의 상한은 11×8×4다.
enum{STATES=11*8*4};
// Node는 물통 수량 3개, 부모 큐 인덱스, 이동 횟수, 이동 이름을 담는다.
typedef struct{int s[3],parent,depth;char move[3];} Node;
static Node q[STATES];
static int seen[STATES];
// 혼합 기수 방식의 key로 세 수량을 하나의 고유 정수에 대응시킨다. seen 배열 인덱스로 사용한다.
static int key(int *s){return (s[0]*8+s[1])*4+s[2];}
int main(void){
    int cap[]={10,7,3},head=0,tail=1;
    // 시작 상태는 (10,0,0)이고 이미 방문했음을 표시한다. 부모가 -1이면 시작점이다.
    q[0]=(Node){{10,0,0},-1,0,""};seen[key(q[0].s)]=1;
    while(head<tail){
        int u=head++;Node a=q[u];
        // BFS에서 목표에 처음 도달하면 최단 이동 횟수임이 보장된다.
        if(a.s[0]==5&&a.s[1]==5&&a.s[2]==0){
            int chain[STATES],n=0;printf("%d",a.depth);
            // 부모 큐 인덱스를 역순으로 따라가며 이동 기록을 모은 뒤 뒤에서부터 출력해 순서를 복원한다.
            for(int k=u;q[k].parent>=0;k=q[k].parent)chain[n++]=k;
            while(n)printf(" %s",q[chain[--n]].move);
            puts("");return 0;
        }
        // 출발 물통 i와 목적 물통 j의 모든 순서 있는 조합을 시도하되 같은 물통은 제외한다.
        for(int i=0;i<3;i++)for(int j=0;j<3;j++){
            if(i==j)continue;
            // 붓는 양은 출발 물통의 남은 양과 목적 물통의 빈 공간 중 작은 값이다. 0이면 상태가 변하지 않는다.
            int room=cap[j]-a.s[j];
            int amt=a.s[i]<room?a.s[i]:room;if(!amt)continue;
            // 현재 상태를 복제해 한 물통에서 그 양을 빼고 다른 쪽에 더한다. 전체 물의 양은 보존된다.
            Node b=a;b.s[i]-=amt;b.s[j]+=amt;
            // 같은 수량에 도달한 경우는 더 탐색할 필요가 없다. 새 상태만 방문 표시하고 이동 정보와 함께 큐에 넣는다.
            int k=key(b.s);if(seen[k])continue;seen[k]=1;
            b.parent=u;b.depth=a.depth+1;
            b.move[0]='A'+i;b.move[1]='A'+j;b.move[2]=0;q[tail++]=b;
        }
    }
    puts("NO SOLUTION");return 0;
}
