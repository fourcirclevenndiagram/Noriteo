#include <algorithm>
#include <array>
#include <iostream>

// Reduce the search to two unknown digits using the clues.
int main() {
    // The digit equations determine a, b and c from d and e.
    for (int e = 0; e <= 9; ++e) {
        for (int d = 0; d <= 9; ++d) {
            const int a = 2*e, b = d+3, c = a-d;
            if (a < 1 || a > 9 || b > 9 || c < 0 || c > 9)
                continue;
            if (a+b+c+d+e != 23) continue;
            std::array<int, 5> digits{a,b,c,d,e};
            std::sort(digits.begin(), digits.end());
            if (std::adjacent_find(digits.begin(), digits.end()) != digits.end())
                continue;
            const int code = 10000*a + 1000*b + 100*c + 10*d + e;
            if (code % 17 == 0) std::cout << code << '\n';
        }
    }
}
