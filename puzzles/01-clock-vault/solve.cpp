// [시계 금고] 단서의 식을 이용해 독립 변수 d와 e만 탐색한다. 9만 개의 정수 대신 최대 100개 조합만 확인한다.
#include <algorithm>
#include <array>
#include <iostream>

// Reduce the search to two unknown digits using the clues.
int main() {
    // The digit equations determine a, b and c from d and e.
    // d와 e의 두 자리를 정하면 a=2e, b=d+3, c=a-d로 나머지 숫자가 결정된다.
    for (int e = 0; e <= 9; ++e) {
        for (int d = 0; d <= 9; ++d) {
            const int a = 2*e, b = d+3, c = a-d;
            // 첫 자리는 1~9, 나머지는 0~9 범위여야 한다. b는 d+3이므로 음수가 될 수 없다.
            if (a < 1 || a > 9 || b > 9 || c < 0 || c > 9)
                continue;
            // 다섯 숫자의 합 조건을 통과한 경우만 중복을 점검한다.
            if (a+b+c+d+e != 23) continue;
            // std::array는 크기가 고정된 배열이다. 정렬하면 중복 숫자가 이웃하게 된다.
            std::array<int, 5> digits{a,b,c,d,e};
            std::sort(digits.begin(), digits.end());
            // adjacent_find가 end()를 돌려주지 않으면 서로 같은 이웃 원소가 있다는 뜻이다.
            if (std::adjacent_find(digits.begin(), digits.end()) != digits.end())
                continue;
            // 원래 자릿수에 10의 거듭제곱을 곱하여 비밀번호를 만들고 17로 나누어떨어지는지 확인한다.
            const int code = 10000*a + 1000*b + 100*c + 10*d + e;
            if (code % 17 == 0) std::cout << code << '\n';
        }
    }
}
