#include <stdio.h>
enum { SIZE = 64, INF = 100000 };
typedef struct { int time, count; } Result;
static const int minutes[] = {1,3,6,8,12,16};
static Result memo[2][SIZE];

static Result solve(int far, int returning) {
    if (far == 63) return (Result){0,1};
    Result *best = &memo[returning][far];
    if (best->time) return *best;
    best->time = INF;
    for (int i = 0; i < 6; ++i) {
        if (((far >> i) & 1) != returning) continue;
        // A return uses just i. Outbound pairs are unordered, so i < j.
        int last = returning ? i : 5;
        for (int j = returning ? i : i+1; j <= last; ++j) {
            if (!returning && (far & (1 << j))) continue;
            int group = (1 << i) | (1 << j);
            if (group == 9 || group == 6 || group == 48) continue; /* AD, BC, EF */
            Result tail = solve(far ^ group, !returning);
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
