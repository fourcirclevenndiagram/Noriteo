#include <array>
#include <iostream>
int main() {
    // A carry from the thousands column is the leading 1 of MELON.
    constexpr int m = 1;
    for (int l = 2; l <= 9; ++l)
    for (int k = 2; k < l; ++k)
    for (int i = 0; i <= 9; ++i)
    for (int w = 0; w <= 9; ++w) {
        const int kiwi = 1000*k + 101*i + 10*w;
        if (kiwi % 4) continue;
        for (int e = 0; e <= 9; ++e) {
            const int lime = 1000*l + 100*i + 10*m + e;
            const int sum = lime + kiwi;
            if (sum/100 != 100*m + 10*e + l) continue;
            int o = sum/10%10, n = sum%10;
            std::array<bool,10> used{};
            bool ok = true;
            for (int digit : {l,i,m,e,k,w,o,n}) {
                if (used[digit]) ok = false;
                used[digit] = true;
            }
            if (ok) std::cout << lime << " + " << kiwi << " = " << sum << '\n';
        }
    }
}
