#include <stdio.h>
static int board[5][5], rows[5], cols[5];
static const int left[] = {0,2,2,0,0}, right[] = {0,3,2,0,2}, top[] = {3,0,0,0,2};

static int visible(int r, int c, int dr, int dc) {
    int high = 0, count = 0;
    for (int i = 0; i < 5; ++i, r += dr, c += dc) {
        int h = board[r][c];
        if (h > high) { high = h; ++count; }
    }
    return count;
}
static void place(int pos) {
    if (pos == 25) {
        for (int r = 0; r < 5; ++r) {
            if (r) putchar(' ');
            for (int c = 0; c < 5; ++c) printf("%d", board[r][c]);
        }
        puts("");
        return;
    }
    int r = pos / 5, c = pos % 5;
    for (int h = 1; h <= 5; ++h) {
        int bit = 1 << h;
        if ((rows[r] | cols[c]) & bit) continue;
        board[r][c] = h;
        if (c == 4 && left[r] && visible(r,0,0,1) != left[r]) continue;
        if (c == 4 && right[r] && visible(r,4,0,-1) != right[r]) continue;
        if (r == 4 && top[c] && visible(0,c,1,0) != top[c]) continue;
        rows[r] |= bit; cols[c] |= bit;
        place(pos+1);
        rows[r] ^= bit; cols[c] ^= bit;
    }
}
int main(void) { place(0); return 0; }
