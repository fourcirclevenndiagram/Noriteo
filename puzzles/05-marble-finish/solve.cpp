#include <algorithm>
#include <iostream>
#include <string>

bool matches(const std::string& order) {
    const auto a=order.find('A'), b=order.find('B'), c=order.find('C');
    const auto d=order.find('D'), e=order.find('E'), f=order.find('F');
    return c==a+2 && b<e && d+1==f && a!=0 && b<d && e<c && f>c;
}

int main() {
    std::string order="ABCDEF";
    // Traverse every lexicographic permutation exactly once.
    do {
        if(matches(order)) std::cout<<order<<'\n';
    } while(std::next_permutation(order.begin(),order.end()));
}
