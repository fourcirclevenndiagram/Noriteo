// [마블 도착 순위] 여섯 선수 A~F의 도착 순열을 6!개 이하로 탐색하면서 순위 단서에 맞는 답을 구한다.
#include <stdio.h>

// pos[선수]는 해당 선수의 0부터 시작하는 순위, order[순위]는 해당 순위의 선수 문자다.
static int pos[6];
static char order[7];

// Each racer receives one position. When a full ranking is built,
// evaluate the clues against the position lookup table.
// step은 지금 결정할 순위이며, used는 이미 순위에 넣은 선수들을 나타내는 비트 마스크다.
static void search(int step,unsigned used) {
    if(step==6) {
        // 모든 순위를 채우면 선수별 위치를 읽어 단서와 비교한다. 예를 들어 c==a+2는 C가 A보다 두 자리 뒤라는 뜻이다.
        int a=pos[0],b=pos[1],c=pos[2],d=pos[3],e=pos[4],f=pos[5];
        // b<e 등은 앞선 순서를 검사한다. d+1==f는 F가 D 바로 다음이라는 뜻이다.
        if(c==a+2 && b<e && d+1==f && a!=0 &&
           b<d && e<c && f>c) puts(order);
        return;
    }
    // 아직 쓰지 않은 선수를 고르고 첫 번째에 A를 배치하는 경우는 미리 제외한다.
    for(int i=0;i<6;++i) {
        unsigned bit=1u<<i;
        if(used&bit) continue;
        if(step==0 && i==0) continue;  // A cannot be first.
        // 순서 배열과 위치 배열에 선택 사항을 반영한다. used|bit는 새 선수까지 포함한 마스크를 하위 호출로 전달한다.
        order[step]='A'+i;
        pos[i]=step;
        // 선수 선택마다 순위 배열을 다음 후보로 덮어쓰고, used는 값으로 전달했으므로 별도의 복구가 필요 없다.
        search(step+1,used|bit);
    }
}

int main(void) {
    // C 문자열 출력에는 널 종료 문자가 필요하다. 순위 문자 6개 다음을 0으로 설정한다.
    order[6]='\0';
    search(0,0);
    return 0;
}
