// [시계 금고] 다섯 자리 비밀번호의 모든 후보(10000~99999)를 검사하는 완전 탐색 풀이.
#include <stdio.h>

/* Reject any repeated digit using a ten-bit membership mask. */
// 각 숫자 0~9를 비트 하나로 표현한다. 이미 사용한 숫자의 비트가 켜져 있으면 중복이다.
static int distinct(const int d[5]) {
    unsigned seen = 0;
    for (int i = 0; i < 5; ++i) {
        // 1u는 부호 없는 정수 리터럴이다. 왼쪽 시프트(<<)로 해당 숫자만 켠 비트를 만든다.
        unsigned flag = 1u << d[i];
        // 비트 AND(&)로 사용 여부를 검사하고, OR(|=)로 현재 숫자를 기록한다. 공간을 적게 쓰는 집합 표현이다.
        if (seen & flag) return 0;
        seen |= flag;
    }
    return 1;
}

// 다섯 자리 양의 정수만 순회하므로 첫 자리가 0인 경우는 애초에 제외된다.
int main(void) {
    for (int code = 10000; code <= 99999; ++code) {
        // 정수 나눗셈으로 상위 숫자를 제거하고 나머지(%10)로 원하는 자릿수를 추출한다.
        int digits[5] = {code/10000, code/1000%10, code/100%10,
                         code/10%10, code%10};
        int a = digits[0], b = digits[1], c = digits[2];
        int d = digits[3], e = digits[4];
        // 중복 금지, 합 23, 세 자리 관계식, 17의 배수 조건을 모두 만족해야 정답이다. &&는 앞 조건이 거짓이면 뒷 조건을 검사하지 않는다.
        if (distinct(digits) && a+b+c+d+e == 23 &&
            a == 2*e && b == d+3 && c == a-d && code%17 == 0)
            // 조건을 만족하는 후보를 출력하며, 모든 후보를 검사하므로 해가 여러 개여도 누락하지 않는다.
            printf("%d\n", code);
    }
    return 0;
}
