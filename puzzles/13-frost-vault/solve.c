#include <stdio.h>
enum { LIMIT = 9 * 9 * 8 };
typedef struct { int y, x, gems, parent; char move; } State;
static const char *floor_map[] = {
    "#########", "#S..#..##", "###...c##", "#....a#.#", "##......#",
    "##.b.#.##", "##......#", "##.#...G#", "#########"
};
static State queue[LIMIT];
static int seen[9][9][8];

static void show(int index) {
    char moves[LIMIT];
    int n = 0;
    while (queue[index].parent >= 0) {
        moves[n++] = queue[index].move;
        index = queue[index].parent;
    }
    printf("%d ", n);
    while (n) putchar(moves[--n]);
    putchar('\n');
}

int main(void) {
    int dy[] = {0,1,0,-1}, dx[] = {1,0,-1,0}, tail = 1;
    queue[0] = (State){1,1,0,-1,0};
    seen[1][1][0] = 1;
    for (int i = 0; i < tail; ++i) {
        State s = queue[i];
        if (floor_map[s.y][s.x] == 'G' && s.gems == 7) {
            show(i);
            return 0;
        }
        for (int d = 0; d < 4; ++d) {
            int y = s.y, x = s.x, gems = s.gems;
            while (floor_map[y+dy[d]][x+dx[d]] != '#') {
                y += dy[d]; x += dx[d];
                char tile = floor_map[y][x];
                if (tile >= 'a' && tile <= 'c') gems |= 1 << (tile-'a');
            }
            if (seen[y][x][gems]) continue;
            seen[y][x][gems] = 1;
            queue[tail++] = (State){y,x,gems,i,"RDLU"[d]};
        }
    }
    puts("NO SOLUTION");
    return 0;
}
