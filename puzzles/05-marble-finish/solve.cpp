// [마블 도착 순위] C++ 표준 라이브러리의 next_permutation으로 A~F 순서의 모든 후보를 만들고 단서를 검사한다.
#include <algorithm>
#include <iostream>
#include <string>

bool matches(const std::string& order) {
    // string::find로 각 선수의 0부터 시작하는 순위 인덱스를 구한다.
    const auto a=order.find('A'), b=order.find('B'), c=order.find('C');
    const auto d=order.find('D'), e=order.find('E'), f=order.find('F');
    // c==a+2는 C가 A보다 두 자리 뒤, d+1==f는 F가 D 바로 다음이라는 의미다. 나머지는 순위의 대소를 비교한다.
    return c==a+2 && b<e && d+1==f && a!=0 && b<d && e<c && f>c;
}

int main() {
    // 사전식 최소 순서인 ABCDEF부터 시작해야 뒤의 모든 순열이 빠짐없이 탐색된다.
    std::string order="ABCDEF";
    // Traverse every lexicographic permutation exactly once.
    // do-while이라 최초 ABCDEF도 먼저 검사한다. next_permutation이 다음 순열을 만들지 못하면 false를 반환한다.
    do {
        // 단서가 모두 참인 순열만 출력한다. 6!=720개의 작은 탐색 공간이라 전수 탐색이 적합하다.
        if(matches(order)) std::cout<<order<<'\n';
    } while(std::next_permutation(order.begin(),order.end()));
}
