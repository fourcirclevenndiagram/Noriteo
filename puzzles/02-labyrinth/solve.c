#include <stdio.h>
#include <string.h>

enum { H=9, W=11, CELLS=H*W };
static const char maze[H][W+1] = {
    "###########",
    "#S..#....G#",
    "#.#.#.###.#",
    "#.#...#...#",
    "#.###.#.#.#",
    "#.....#.#.#",
    "###.###.#.#",
    "#.........#",
    "###########"
};
static const int dr[] = {-1,0,1,0}, dc[] = {0,1,0,-1};
static const char direction[] = "URDL";

int main(void) {
    int parent[CELLS], queue[CELLS], head=0, tail=0, start=-1, goal=-1;
    char move[CELLS];
    for (int i=0; i<CELLS; ++i) {
        parent[i] = -1;
        if (maze[i/W][i%W]=='S') start=i;
        if (maze[i/W][i%W]=='G') goal=i;
    }
    if (start < 0 || goal < 0) return 1;
    queue[tail++]=start;
    parent[start]=start;
    while (head<tail && parent[goal]<0) {
        int u=queue[head++];
        for (int k=0;k<4;++k) {
            int r=u/W+dr[k], c=u%W+dc[k];
            if (r<0 || r>=H || c<0 || c>=W || maze[r][c]=='#') continue;
            int v=r*W+c;
            if (parent[v]>=0) continue;
            parent[v]=u;
            move[v]=direction[k];
            queue[tail++]=v;
        }
    }
    if (parent[goal]<0) { puts("NO PATH"); return 0; }
    // Reconstruct through parent pointers instead of copying whole paths.
    char reversed[CELLS];
    int length=0;
    for (int u=goal; u!=start; u=parent[u]) reversed[length++]=move[u];
    printf("%d ", length);
    while (length>0) putchar(reversed[--length]);
    putchar('\n');
    return 0;
}
