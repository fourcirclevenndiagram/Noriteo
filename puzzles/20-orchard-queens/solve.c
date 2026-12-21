#include <stdio.h>
static const char *region[] = {
    "DDDEEHHH", "DDDEEHHH", "GGGAHHHH", "GGAAAHFF",
    "GAAAAFFF", "AAAAAFFB", "AAACCCBB", "ACCCCCCB"
};
static char path[9];
static void search(int r, int cols, int up, int down, int areas) {
    if (r == 8) { puts(path); return; }
    for (int c = 0; c < 8; ++c) {
        int col = 1 << c, u = 1 << (r+c), d = 1 << (r-c+7);
        int area = 1 << (region[r][c]-'A');
        if ((cols&col) || (up&u) || (down&d) || (areas&area)) continue;
        path[r] = '1'+c;
        search(r+1, cols|col, up|u, down|d, areas|area);
    }
}
int main(void) { search(0,0,0,0,0); return 0; }
