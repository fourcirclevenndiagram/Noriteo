// [미로] 너비 우선 탐색(BFS)으로 S에서 G까지 최단 경로를 구하고, 부모 배열로 이동 순서를 복원한다.
#include <stdio.h>
#include <string.h>

// H는 높이, W는 너비, CELLS는 총 칸 수다. char 배열의 W+1은 문자열 끝의 널 문자를 위한 공간이다.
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
// 행/열의 변화량과 이동 문자 U,R,D,L을 같은 인덱스로 연결한다.
static const int dr[] = {-1,0,1,0}, dc[] = {0,1,0,-1};
static const char direction[] = "URDL";

int main(void) {
    // queue는 정수 칸 번호의 FIFO 큐, parent는 방문 이전 칸, move는 해당 칸으로 진입한 방향이다.
    int parent[CELLS], queue[CELLS], head=0, tail=0, start=-1, goal=-1;
    char move[CELLS];
    // 칸 번호 i를 i/W 행과 i%W 열로 분해한다. parent를 -1로 초기화해 미방문 상태를 나타낸다.
    for (int i=0; i<CELLS; ++i) {
        parent[i] = -1;
        if (maze[i/W][i%W]=='S') start=i;
        if (maze[i/W][i%W]=='G') goal=i;
    }
    if (start < 0 || goal < 0) return 1;
    // 시작점이 자기 자신을 부모로 가지게 해서 출발점을 다시 큐에 넣는 일을 방지한다.
    queue[tail++]=start;
    parent[start]=start;
    // head에서 꺼내고 tail에 추가한다. 이동 비용이 동일하면 BFS가 처음 발견한 목표 경로가 최단이다.
    while (head<tail && parent[goal]<0) {
        int u=queue[head++];
        for (int k=0;k<4;++k) {
            int r=u/W+dr[k], c=u%W+dc[k];
            // 범위를 넘거나 벽(#)인 이웃을 건너뛴다. || 단축 평가 덕분에 범위 검사 실패 시 배열 접근을 하지 않는다.
            if (r<0 || r>=H || c<0 || c>=W || maze[r][c]=='#') continue;
            int v=r*W+c;
            // 부모 번호가 이미 정해진 칸은 방문 처리되었으므로 다시 큐에 넣지 않는다.
            if (parent[v]>=0) continue;
            parent[v]=u;
            move[v]=direction[k];
            queue[tail++]=v;
        }
    }
    if (parent[goal]<0) { puts("NO PATH"); return 0; }
    // 전체 경로를 각 큐 항목에 복사하지 않고 이동 방향과 이전 칸만 저장해 메모리를 절약한다.
    // Reconstruct through parent pointers instead of copying whole paths.
    char reversed[CELLS];
    int length=0;
    // 목표에서 출발점까지 역방향으로 부모를 따라간 뒤 배열을 뒤에서부터 읽어 실제 이동 순서를 복원한다.
    for (int u=goal; u!=start; u=parent[u]) reversed[length++]=move[u];
    printf("%d ", length);
    while (length>0) putchar(reversed[--length]);
    putchar('\n');
    return 0;
}
