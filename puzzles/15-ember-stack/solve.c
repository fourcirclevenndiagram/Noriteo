// Ember Stack: 부호가 있는 6개 블록을 최소 횟수의 접두 구간 뒤집기로 정렬한다.
// BFS(너비 우선 탐색)는 간선 비용이 모두 1일 때 최단 경로를 처음 발견한다.
#include <stdio.h>
#include <string.h>

// 순열 6! = 720가지 × 방향 비트 2^6 = 64가지 상태를 준비한다.
enum { N = 6, STATES = 720 * 64 };
// 현재 배열, 부모 노드 인덱스, 마지막 뒤집기 길이를 함께 보관한다.
typedef struct { int a[N], parent, move; } Node;
static Node queue[STATES];
static int seen[STATES];

/* A permutation rank and six sign bits uniquely identify a stack. */
// 절댓값 순열의 순위를 팩토리얼 진법으로 만들고, 부호 6비트를 붙여 배열 인덱스로 사용한다.
static int key(const int a[]) {
    int rank = 0, signs = 0;
    for (int i = 0; i < N; ++i) {
        // 현재 블록보다 절댓값이 작은 뒤쪽 블록 수가 순열 순위의 다음 자릿수다. 제곱으로 부호를 무시한다.
        int smaller = 0;
        for (int j = i+1; j < N; ++j)
            if (a[j]*a[j] < a[i]*a[i]) ++smaller;
        rank = rank * (N-i) + smaller;
        signs = signs * 2 + (a[i] < 0);
    }
    return rank * 64 + signs;
}
int main(void) {
    const int target[N] = {1,2,3,4,5,6};
    // 최초 상태를 큐와 방문 배열에 넣는다. tail은 다음 삽입 위치다.
    queue[0] = (Node){{-2,3,-5,6,4,-1},-1,0};
    seen[key(queue[0].a)] = 1;
    int tail = 1;
    // 큐를 앞에서 뒤로 읽으므로 깊이가 작은 상태부터 처리한다.
    for (int h = 0; h < tail; ++h) {
        Node s = queue[h];
        if (!memcmp(s.a, target, sizeof target)) {
            // 부모 연결을 거슬러 뒤집기 길이를 모은 다음 역순 출력하여 실행 순서를 복원한다.
            int moves[STATES], n = 0;
            for (int i = h; i != 0; i = queue[i].parent)
                moves[n++] = queue[i].move;
            printf("%d ", n);
            while (n) printf("%d", moves[--n]);
            puts("");
            return 0;
        }
        // 길이 k(2 이상)의 접두 구간을 역순으로 읽고 각 부호를 반전한다.
        for (int k = 2; k <= N; ++k) {
            Node next = s;
            for (int j = 0; j < k; ++j) next.a[j] = -s.a[k-1-j];
            int id = key(next.a);
            // 동일한 배열 상태는 다시 큐에 넣지 않는다. 첫 방문이 최단 거리이기 때문이다.
            if (seen[id]) continue;
            seen[id] = 1;
            next.parent = h; next.move = k;
            queue[tail++] = next;
        }
    }
    puts("NO SOLUTION");
    return 0;
}
