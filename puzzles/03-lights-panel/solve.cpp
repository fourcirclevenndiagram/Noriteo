#include <array>
#include <cstdint>
#include <iostream>
#include <limits>

// Represent the panel and each possible press as a 16-bit mask.
int main() {
    const std::array<const char*,4> rows{"0101","0110","1100","1000"};
    unsigned initial=0;
    std::array<unsigned,16> toggle{};
    for (int i=0; i<16; ++i) {
        int r=i/4,c=i%4;
        if (rows[r][c]=='1') initial|=1u<<i;
        for(int j=0;j<16;++j) {
            int y=j/4,x=j%4;
            int dy=y-r,dx=x-c;
            if(dy*dy+dx*dx<=1) toggle[i]|=1u<<j;
        }
    }
    unsigned best_mask=0;
    int best=17;
    // Each cell needs at most one press: two presses cancel.
    for (unsigned mask=0;mask<(1u<<16);++mask) {
        unsigned state=initial;
        int count=0;
        for(int i=0;i<16;++i) {
            if(mask&(1u<<i)) { state^=toggle[i]; ++count; }
        }
        if(state==0 && count<best) { best=count; best_mask=mask; }
    }
    if(best==17) { std::cout<<"NO SOLUTION\n"; return 0; }
    std::cout<<best;
    for(int i=0;i<16;++i)
        if(best_mask&(1u<<i)) std::cout<<" "<<i/4+1<<","<<i%4+1;
    std::cout<<'\n';
}
