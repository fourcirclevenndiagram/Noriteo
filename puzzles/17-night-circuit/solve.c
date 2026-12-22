// Night Circuit: 방향별 이동 비용과 순서 제약이 있는 순회 경로를 DFS/백트래킹으로 최소화한다.
#include <stdio.h>
#include <string.h>
// 행은 출발 정점, 열은 도착 정점이다. 비용이 비대칭이므로 역방향도 별도로 읽는다.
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
// depth는 방문 수, used는 방문 비트마스크, u는 현재 정점, sum은 비용이다.
static void visit(int depth, int used, int u, int sum) {
    // 비용이 계속 증가하므로 이미 최적값 이상이라면 더 진행할 필요가 없다.
    if (sum >= best) return;
    // 모든 정점을 지나면 A로 돌아가는 비용을 추가하고 더 짧다면 경로를 복사한다.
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
        // 1<<v로 v번 정점 비트를 검사한다. 이후 E 이전 B, D 이전 F, C-G 금지 조건을 적용한다.
        if (used & (1 << v)) continue;
        if (v == 4 && !(used & (1 << 1))) continue;
        if (v == 3 && !(used & (1 << 5))) continue;
        if ((u == 2 && v == 6) || (u == 6 && v == 2)) continue;
        // 현재 깊이에 문자를 쓰고 OR로 방문 비트를 켜서 재귀 호출한다. used가 값 전달이므로 복구할 필요는 없다.
        route[depth] = 'A'+v;
        visit(depth+1, used | (1 << v), v, sum+cost[u][v]);
    }
}
int main(void) {
    // A(인덱스 0)를 방문한 비트마스크 1부터 시작한다.
    visit(1,1,0,0);
    printf("%d %s\n", best, winner);
    return 0;
}
