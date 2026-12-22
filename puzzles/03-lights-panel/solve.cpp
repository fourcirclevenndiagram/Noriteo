// [전등 끄기] 4×4 보드를 16비트 정수로 표현해 총 2^16개 누름 조합을 전수 탐색한다.
#include <array>
#include <cstdint>
#include <iostream>
#include <limits>

// Represent the panel and each possible press as a 16-bit mask.
int main() {
    const std::array<const char*,4> rows{"0101","0110","1100","1000"};
    // initial은 초기 전등 상태의 비트 마스크, toggle[i]는 i번째 버튼으로 반전될 비트 집합이다.
    unsigned initial=0;
    std::array<unsigned,16> toggle{};
    // 행/열을 0~3 범위로 계산하고 초기 전등이 켜져 있으면 대응 비트에 1을 기록한다.
    for (int i=0; i<16; ++i) {
        int r=i/4,c=i%4;
        if (rows[r][c]=='1') initial|=1u<<i;
        // 거리 제곱 dy²+dx²가 1 이하면 자기 자신이나 상하좌우 칸이므로 누름의 영향을 받는다.
        for(int j=0;j<16;++j) {
            int y=j/4,x=j%4;
            int dy=y-r,dx=x-c;
            if(dy*dy+dx*dx<=1) toggle[i]|=1u<<j;
        }
    }
    // best_mask는 최적 버튼 집합이며, best=17은 아직 답이 없다는 표시다.
    unsigned best_mask=0;
    int best=17;
    // Each cell needs at most one press: two presses cancel.
    // 같은 칸을 두 번 누르면 효과가 상쇄된다. 따라서 각 칸을 누를지 말지만 조합으로 표현하면 충분하다.
    for (unsigned mask=0;mask<(1u<<16);++mask) {
        unsigned state=initial;
        int count=0;
        for(int i=0;i<16;++i) {
            // XOR(^=)는 toggle의 1인 비트만 뒤집으므로 여러 버튼의 영향을 차례로 합성한다.
            if(mask&(1u<<i)) { state^=toggle[i]; ++count; }
        }
        // 모든 전등이 꺼진 상태는 비트 마스크 0이다. 그중 누름 횟수가 더 작은 경우를 보관한다.
        if(state==0 && count<best) { best=count; best_mask=mask; }
    }
    if(best==17) { std::cout<<"NO SOLUTION\n"; return 0; }
    std::cout<<best;
    // 최적 마스크를 다시 읽어 누르는 칸만 골라 1부터 시작하는 행·열 좌표로 출력한다.
    for(int i=0;i<16;++i)
        if(best_mask&(1u<<i)) std::cout<<" "<<i/4+1<<","<<i%4+1;
    std::cout<<'\n';
}
