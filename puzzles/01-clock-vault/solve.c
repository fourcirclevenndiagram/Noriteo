#include <stdio.h>

/* Reject any repeated digit using a ten-bit membership mask. */
static int distinct(const int d[5]) {
    unsigned seen = 0;
    for (int i = 0; i < 5; ++i) {
        unsigned flag = 1u << d[i];
        if (seen & flag) return 0;
        seen |= flag;
    }
    return 1;
}

int main(void) {
    for (int code = 10000; code <= 99999; ++code) {
        int digits[5] = {code/10000, code/1000%10, code/100%10,
                         code/10%10, code%10};
        int a = digits[0], b = digits[1], c = digits[2];
        int d = digits[3], e = digits[4];
        if (distinct(digits) && a+b+c+d+e == 23 &&
            a == 2*e && b == d+3 && c == a-d && code%17 == 0)
            printf("%d\n", code);
    }
    return 0;
}
