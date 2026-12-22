// Clockwork: 1~5000 사이 경과 시간 중 다섯 시계에서 정확히 하나만 틀린 시간을 찾는다.
// 나머지 연산 t % period가 정상 시계의 표시값이다.
#include <array>
#include <iostream>
int main() {
    // period와 dial의 같은 인덱스가 한 시계의 주기와 현재 표시값이다.
    const std::array<int,5> period{5,7,9,11,13}, dial{4,6,1,8,9};
    // Hypothesize which clock failed and step by a working period.
    for (int bad = 0; bad < 5; ++bad) {
        // 고장 후보와 다른 정상 시계를 기준으로 삼는다. 해당 나머지를 만족하는 시간만 주기 단위로 검사한다.
        const int anchor = (bad + 1) % 5;
        for (int t = dial[anchor]; t <= 5000; t += period[anchor]) {
            if (t < 1) continue;
            // 정상 시계는 나머지가 표시값과 같고 고장 후보만 달라야 한다.
            bool ok = true;
            for (int i = 0; i < 5; ++i)
                // 두 불리언을 비교한다. 나머지 불일치 여부와 고장 후보 여부가 다르면 조건 위반이다.
                if ((t % period[i] != dial[i]) != (i == bad)) ok = false;
            if (ok) std::cout << t << ' ' << char('A'+bad) << '\n';
        }
    }
}
