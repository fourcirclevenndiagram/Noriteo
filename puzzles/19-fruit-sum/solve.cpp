// Fruit Sum: 서로 다른 문자를 서로 다른 숫자로 치환하여 LIME + KIWI = MELON을 만족시킨다.
#include <array>
#include <iostream>
int main() {
    // A carry from the thousands column is the leading 1 of MELON.
    // 4자리 수 두 개의 합이 5자리라면 맨 앞자리는 1이다. M을 1로 고정하여 후보 수를 줄인다.
    constexpr int m = 1;
    // L과 K는 2 이상이며 K<L 조건을 반영한다. I와 W는 0~9를 순회한다.
    for (int l = 2; l <= 9; ++l)
    for (int k = 2; k < l; ++k)
    for (int i = 0; i <= 9; ++i)
    for (int w = 0; w <= 9; ++w) {
        // K,I,W,I를 자릿값으로 전개한다. 4로 나누어떨어지지 않는 후보는 제외한다.
        const int kiwi = 1000*k + 101*i + 10*w;
        if (kiwi % 4) continue;
        for (int e = 0; e <= 9; ++e) {
            const int lime = 1000*l + 100*i + 10*m + e;
            // 합을 계산하여 MEL의 세 자릿수가 일치하는지 검사한다. 정수 나눗셈으로 끝의 두 자리를 제거한다.
            const int sum = lime + kiwi;
            if (sum/100 != 100*m + 10*e + l) continue;
            // O와 N은 합의 십의 자리와 일의 자리에서 바로 얻는다.
            int o = sum/10%10, n = sum%10;
            std::array<bool,10> used{};
            bool ok = true;
            // bool 배열을 사용해 8개 문자가 같은 숫자를 공유하지 않는지 확인한다.
            for (int digit : {l,i,m,e,k,w,o,n}) {
                if (used[digit]) ok = false;
                used[digit] = true;
            }
            if (ok) std::cout << lime << " + " << kiwi << " = " << sum << '\n';
        }
    }
}
