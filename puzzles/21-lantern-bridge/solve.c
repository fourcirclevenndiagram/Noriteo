// Lantern Bridge: 건너편 6명 전원 도착까지의 최소 시간과 최적 경로 수를 상태 DP로 구한다.
// 갈 때는 두 명, 돌아올 때는 한 명이며 특정 짝은 금지된다.
#include <stdio.h>
// 6명 상태를 2^6=64개 비트마스크로 표현한다. Result는 최소 시간과 그 시간의 방법 수를 묶는다.
enum { SIZE = 64, INF = 100000 };
typedef struct { int time, count; } Result;
static const int minutes[] = {1,3,6,8,12,16};
static Result memo[2][SIZE];

// far의 비트는 건너편에 있는 사람, returning은 랜턴을 가지고 돌아오는 단계인지 나타낸다.
static Result solve(int far, int returning) {
    // 63은 하위 6비트가 모두 1이다. 남은 비용 없이 완료되는 방법 하나를 반환한다.
    if (far == 63) return (Result){0,1};
    // 같은 상태는 memo에서 재사용한다. 가능한 최적 시간이 아직 없으므로 0을 미계산 표시로 사용한다.
    Result *best = &memo[returning][far];
    if (best->time) return *best;
    best->time = INF;
    for (int i = 0; i < 6; ++i) {
        // 진행 방향에 맞는 쪽에 있는 사람만 선택한다. 복귀는 i=j, 전진은 순서 없는 i<j 쌍이다.
        if (((far >> i) & 1) != returning) continue;
        // A return uses just i. Outbound pairs are unordered, so i < j.
        int last = returning ? i : 5;
        for (int j = returning ? i : i+1; j <= last; ++j) {
            if (!returning && (far & (1 << j))) continue;
            // 해당 사람의 비트를 합쳐 이동 집합을 만든다. 9=AD, 6=BC, 48=EF는 금지 조합이다.
            int group = (1 << i) | (1 << j);
            if (group == 9 || group == 6 || group == 48) continue; /* AD, BC, EF */
            // XOR로 두 편 사이 위치를 전환하고 방향을 뒤집어 남은 최적해를 재귀 계산한다.
            Result tail = solve(far ^ group, !returning);
            // 시간 배열이 오름차순이므로 i<=j인 이동 시간은 minutes[j]다. 더 짧으면 방법 수를 교체하고 같으면 합친다.
            int cost = minutes[j] + tail.time;
            if (cost < best->time) *best = (Result){cost,tail.count};
            else if (cost == best->time) best->count += tail.count;
        }
    }
    return *best;
}
int main(void) {
    Result best = solve(0,0);
    printf("%d %d\n",best.time,best.count);
    return 0;
}
