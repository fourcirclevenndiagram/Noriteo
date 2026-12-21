#include <array>
#include <iostream>
int main() {
    const std::array<int,5> period{5,7,9,11,13}, dial{4,6,1,8,9};
    // Hypothesize which clock failed and step by a working period.
    for (int bad = 0; bad < 5; ++bad) {
        const int anchor = (bad + 1) % 5;
        for (int t = dial[anchor]; t <= 5000; t += period[anchor]) {
            if (t < 1) continue;
            bool ok = true;
            for (int i = 0; i < 5; ++i)
                if ((t % period[i] != dial[i]) != (i == bad)) ok = false;
            if (ok) std::cout << t << ' ' << char('A'+bad) << '\n';
        }
    }
}
