#include <array>
#include <iostream>
int main(){
    const std::array<int,5> weights{2,5,9,14,23};
    std::array<int,5> best{};
    int fewest=6;
    // Ternary enumeration: each digit corresponds to left, unused, right.
    for(int mask=0;mask<243;mask++){
        int code=mask,sum=0,count=0;
        std::array<int,5> signs{};
        for(int i=0;i<5;i++){
            signs[i]=code%3-1;code/=3;
            sum+=signs[i]*weights[i];count+=signs[i]!=0;
        }
        if(sum==29&&count<fewest){fewest=count;best=signs;}
    }
    if(fewest==6){std::cout<<"NO SOLUTION\n";return 0;}
    std::cout<<fewest;for(int n:best)std::cout<<" "<<n;std::cout<<"\n";
}
