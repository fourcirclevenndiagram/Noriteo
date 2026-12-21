#include <stdio.h>
#include <string.h>

enum { N = 6, STATES = 720 * 64 };
typedef struct { int a[N], parent, move; } Node;
static Node queue[STATES];
static int seen[STATES];

/* A permutation rank and six sign bits uniquely identify a stack. */
static int key(const int a[]) {
    int rank = 0, signs = 0;
    for (int i = 0; i < N; ++i) {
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
    queue[0] = (Node){{-2,3,-5,6,4,-1},-1,0};
    seen[key(queue[0].a)] = 1;
    int tail = 1;
    for (int h = 0; h < tail; ++h) {
        Node s = queue[h];
        if (!memcmp(s.a, target, sizeof target)) {
            int moves[STATES], n = 0;
            for (int i = h; i != 0; i = queue[i].parent)
                moves[n++] = queue[i].move;
            printf("%d ", n);
            while (n) printf("%d", moves[--n]);
            puts("");
            return 0;
        }
        for (int k = 2; k <= N; ++k) {
            Node next = s;
            for (int j = 0; j < k; ++j) next.a[j] = -s.a[k-1-j];
            int id = key(next.a);
            if (seen[id]) continue;
            seen[id] = 1;
            next.parent = h; next.move = k;
            queue[tail++] = next;
        }
    }
    puts("NO SOLUTION");
    return 0;
}
