// 얼음 금고: 한 방향으로 벽 앞까지 미끄러지는 횟수를 최소화하면서 보석 3개를 모아 G에 멈추는 BFS 탐색이다.
#include <stdio.h>
// 상태는 9×9 위치와 3비트 보석 조합(8가지)으로 구성된다. BFS 큐는 그 개수보다 클 필요가 없다.
enum { LIMIT = 9 * 9 * 8 };
typedef struct { int y, x, gems, parent; char move; } State;
// 벽 #으로 둘러싸인 보드: S는 출발점, G는 목표, a~c는 지나면서 획득하는 보석이다.
static const char *floor_map[] = {
    "#########", "#S..#..##", "###...c##", "#....a#.#", "##......#",
    "##.b.#.##", "##......#", "##.#...G#", "#########"
};
// seen은 좌표만이 아니라 보석 마스크도 함께 인덱싱한다. 같은 위치에서도 모은 보석이 다르면 다른 상태다.
static State queue[LIMIT];
static int seen[9][9][8];

// 부모 인덱스와 단일 이동 문자를 역추적해 정답 경로를 복원한다.
static void show(int index) {
    char moves[LIMIT];
    int n = 0;
    while (queue[index].parent >= 0) {
        moves[n++] = queue[index].move;
        index = queue[index].parent;
    }
    printf("%d ", n);
    // 부모 추적은 역순이므로 배열 끝부터 출력하여 출발점에서 목표까지의 방향으로 되돌린다.
    while (n) putchar(moves[--n]);
    putchar('\n');
}

int main(void) {
    // R, D, L, U 방향에 대응하는 좌표 변화량으로 미끄러짐을 계산한다.
    int dy[] = {0,1,0,-1}, dx[] = {1,0,-1,0}, tail = 1;
    queue[0] = (State){1,1,0,-1,0};
    seen[1][1][0] = 1;
    // tail로 계속 늘어나는 FIFO 큐를 앞에서부터 검사한다. 처음 만난 해가 최소 이동 횟수다.
    for (int i = 0; i < tail; ++i) {
        State s = queue[i];
        // G에 멈추고 세 보석을 모두 가진 경우(2진수 111=7)만 목표로 인정한다.
        if (floor_map[s.y][s.x] == 'G' && s.gems == 7) {
            show(i);
            return 0;
        }
        for (int d = 0; d < 4; ++d) {
            int y = s.y, x = s.x, gems = s.gems;
            // 벽을 만나기 직전까지 계속 이동하며, 지나가는 보석의 비트를 OR로 1로 설정한다.
            while (floor_map[y+dy[d]][x+dx[d]] != '#') {
                y += dy[d]; x += dx[d];
                char tile = floor_map[y][x];
                if (tile >= 'a' && tile <= 'c') gems |= 1 << (tile-'a');
            }
            // 이미 본 좌표와 보석 조합은 더 긴 경로에서 다시 검사할 필요가 없다. 처음 발견 시 부모 상태와 이동을 저장한다.
            if (seen[y][x][gems]) continue;
            seen[y][x][gems] = 1;
            queue[tail++] = (State){y,x,gems,i,"RDLU"[d]};
        }
    }
    puts("NO SOLUTION");
    return 0;
}
