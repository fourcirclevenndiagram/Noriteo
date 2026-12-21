#include <algorithm>
#include <iostream>
#include <string>
int main() {
    const int cost[7][7] = {
        {0,9,2,14,8,2,5},
    {5,0,5,4,2,12,13},
    {10,7,0,7,16,7,16},
    {13,6,13,0,11,9,11},
    {6,4,12,4,0,6,15},
    {15,2,17,4,4,0,16},
    {3,12,12,12,11,6,0}
    };
    int best = 100000;
    std::string middle = "BCDEFG", winner;
    do {
        if (middle.find('B') > middle.find('E')) continue;
        if (middle.find('F') > middle.find('D')) continue;
        if (middle.find("CG") != std::string::npos ||
            middle.find("GC") != std::string::npos) continue;
        const std::string route = "A" + middle + "A";
        int total = 0;
        for (int i = 1; i < 8; ++i)
            total += cost[route[i-1]-'A'][route[i]-'A'];
        if (total < best) { best = total; winner = route; }
    } while (std::next_permutation(middle.begin(),middle.end()));
    std::cout << best << ' ' << winner << '\n';
}
