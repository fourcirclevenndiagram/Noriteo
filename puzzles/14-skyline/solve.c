// 스카이라인: 높이 1~5를 각 행과 열에 중복 없이 배치하면서 좌우/상단 가시성 단서를 만족하는 모든 해를 찾는다.
#include <stdio.h>
// rows/cols는 각 행/열에서 이미 사용한 높이를 비트로 기록한다. 단서가 0이면 제약이 없다.
static int board[5][5], rows[5], cols[5];
static const int left[] = {0,2,2,0,0}, right[] = {0,3,2,0,2}, top[] = {3,0,0,0,2};

// 시작 좌표와 행/열 증가량을 받아 5칸을 순회하며 지금까지보다 더 높은 건물이 보이는 횟수를 센다.
static int visible(int r, int c, int dr, int dc) {
    int high = 0, count = 0;
    for (int i = 0; i < 5; ++i, r += dr, c += dc) {
        int h = board[r][c];
        if (h > high) { high = h; ++count; }
    }
    return count;
}
// pos는 행 우선 순서의 채울 칸(0~24)이다. 재귀로 가능한 높이를 시도하며 불일치 후보는 제거한다.
static void place(int pos) {
    // 모든 25개 칸을 만족하게 채우면 격자의 각 행을 출력한다.
    if (pos == 25) {
        for (int r = 0; r < 5; ++r) {
            if (r) putchar(' ');
            for (int c = 0; c < 5; ++c) printf("%d", board[r][c]);
        }
        puts("");
        return;
    }
    // 정수 몫과 나머지로 일차원 인덱스를 행/열 좌표로 바꾼다.
    int r = pos / 5, c = pos % 5;
    for (int h = 1; h <= 5; ++h) {
        // 높이 h에 해당하는 비트로 해당 행이나 열에서 이미 쓰인 높이인지 확인한다.
        int bit = 1 << h;
        if ((rows[r] | cols[c]) & bit) continue;
        board[r][c] = h;
        // 행이 완성된 순간 좌우 단서를 검사하고, 열이 완성된 순간 위쪽 단서를 검사한다. 잘못된 후보를 조기에 가지치기한다.
        if (c == 4 && left[r] && visible(r,0,0,1) != left[r]) continue;
        if (c == 4 && right[r] && visible(r,4,0,-1) != right[r]) continue;
        if (r == 4 && top[c] && visible(0,c,1,0) != top[c]) continue;
        // 현재 높이 사용을 기록하고 다음 칸을 재귀 탐색한다. 탐색 후 XOR로 새로 추가했던 비트만 복원한다.
        rows[r] |= bit; cols[c] |= bit;
        place(pos+1);
        rows[r] ^= bit; cols[c] ^= bit;
    }
}
int main(void) { place(0); return 0; }
