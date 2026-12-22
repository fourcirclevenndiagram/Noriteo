// 양팔 저울: 추를 -1(반대편), 0(미사용), +1(더하는 편) 중 한 곳에 두어 순합 29를 만들 때 최소 추 개수를 찾는다.
#include <array>
#include <iostream>
int main(){
    // 5개 추의 무게와 최적 배치 배열이다. 추를 6개 쓸 수는 없으므로 6은 해 없음의 초기값이다.
    const std::array<int,5> weights{2,5,9,14,23};
    std::array<int,5> best{};
    int fewest=6;
    // Ternary enumeration: each digit corresponds to left, unused, right.
    // 3가지 선택을 5번하면 3^5=243개다. mask를 3진수 5자리로 해석해 모든 조합을 생성한다.
    for(int mask=0;mask<243;mask++){
        int code=mask,sum=0,count=0;
        std::array<int,5> signs{};
        for(int i=0;i<5;i++){
            // 3으로 나눈 나머지 0,1,2에서 1을 빼면 -1,0,+1이 된다. 몫으로 다음 자리를 추출한다.
            signs[i]=code%3-1;code/=3;
            // 가중치의 부호 있는 합과 0이 아닌 선택의 개수를 누적한다. bool 비교값은 0/1로 더해진다.
            sum+=signs[i]*weights[i];count+=signs[i]!=0;
        }
        // 정확한 무게 차이를 이루고 지금까지보다 사용한 추가 적을 때만 최선 결과를 저장한다.
        if(sum==29&&count<fewest){fewest=count;best=signs;}
    }
    // 해가 없으면 메시지를 출력하고, 있으면 최소 개수와 각 추의 방향을 출력한다.
    if(fewest==6){std::cout<<"NO SOLUTION\n";return 0;}
    std::cout<<fewest;for(int n:best)std::cout<<" "<<n;std::cout<<"\n";
}
