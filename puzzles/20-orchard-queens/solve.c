// Orchard Queens: 퀸 8개가 행·열·대각선·영역에서 충돌하지 않는 배치를 비트마스크로 탐색한다.
#include <stdio.h>
// 문자 A~H가 각 칸의 영역을 나타낸다.
static const char *region[] = {
    "DDDEEHHH", "DDDEEHHH", "GGGAHHHH", "GGAAAHFF",
    "GAAAAFFF", "AAAAAFFB", "AAACCCBB", "ACCCCCCB"
};
static char path[9];
// r은 현재 행이고 나머지 정수는 사용한 열, 두 대각선, 영역의 비트 집합이다.
static void search(int r, int cols, int up, int down, int areas) {
    // 모든 행을 채우면 1 기반 열 번호 문자열을 출력한다. 전역 path의 마지막 바이트는 초기 0으로 남는다.
    if (r == 8) { puts(path); return; }
    for (int c = 0; c < 8; ++c) {
        // 열 c, 대각선 r+c 및 r-c+7, 영역 문자 인덱스를 각 비트로 바꾼다. +7은 음수 인덱스를 피한다.
        int col = 1 << c, u = 1 << (r+c), d = 1 << (r-c+7);
        int area = 1 << (region[r][c]-'A');
        // 비트 AND 결과가 0이 아니면 기존 퀸과 충돌한다.
        if ((cols&col) || (up&u) || (down&d) || (areas&area)) continue;
        path[r] = '1'+c;
        // 비트 OR로 선택한 자리의 제약을 추가한다. 정수 인자는 복사되므로 재귀가 돌아오면 별도 해제가 필요 없다.
        search(r+1, cols|col, up|u, down|d, areas|area);
    }
}
int main(void) { search(0,0,0,0,0); return 0; }
