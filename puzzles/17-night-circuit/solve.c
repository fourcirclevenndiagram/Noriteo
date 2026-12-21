#include <stdio.h>
#include <string.h>
static const int cost[7][7] = {
    {0,9,2,14,8,2,5},
    {5,0,5,4,2,12,13},
    {10,7,0,7,16,7,16},
    {13,6,13,0,11,9,11},
    {6,4,12,4,0,6,15},
    {15,2,17,4,4,0,16},
    {3,12,12,12,11,6,0}
};
static char route[9] = "A", winner[9];
static int best = 100000;
static void visit(int depth, int used, int u, int sum) {
    if (sum >= best) return;
    if (depth == 7) {
        sum += cost[u][0];
        if (sum < best) {
            best = sum;
            route[depth] = 'A';
            strcpy(winner,route);
        }
        return;
    }
    for (int v = 1; v < 7; ++v) {
        if (used & (1 << v)) continue;
        if (v == 4 && !(used & (1 << 1))) continue;
        if (v == 3 && !(used & (1 << 5))) continue;
        if ((u == 2 && v == 6) || (u == 6 && v == 2)) continue;
        route[depth] = 'A'+v;
        visit(depth+1, used | (1 << v), v, sum+cost[u][v]);
    }
}
int main(void) {
    visit(1,1,0,0);
    printf("%d %s\n", best, winner);
    return 0;
}
