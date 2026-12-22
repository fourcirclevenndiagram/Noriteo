// 스카이라인: 높이 1~5의 순열로 각 행 후보를 만들고 열 중복과 위쪽 단서를 만족하는 배치를 찾는다.
#include <algorithm>
#include <array>
#include <iostream>
#include <vector>
// Row는 길이 5인 배열 타입이며 0 단서는 지정되지 않은 제약이다. options는 각 행의 통과 후보들이다.
using Row = std::array<int,5>;
const Row leftClue{0,2,2,0,0}, rightClue{0,3,2,0,2}, top{3,0,0,0,2};
std::vector<Row> options[5];
Row grid[5];
// 한 방향에서 순회하며 지금까지 최대 높이보다 큰 값이 나타날 때마다 보이는 건물로 센다.
int visible(Row a) {
    int high = 0, count = 0;
    for (int x : a) if (x > high) { high = x; ++count; }
    return count;
}
// r번째 행에 가능한 후보를 배치하는 재귀 탐색이다.
void search(int r) {
    // 모든 행을 배치했으면 각 열을 위에서 읽어 상단 단서를 검사한다. 조건을 만족한 배치만 출력한다.
    if (r == 5) {
        for (int c = 0; c < 5; ++c) {
            Row col{};
            for (int y = 0; y < 5; ++y) col[y] = grid[y][c];
            if (top[c] && visible(col) != top[c]) return;
        }
        for (int y = 0; y < 5; ++y) {
            if (y) std::cout << ' ';
            for (int v : grid[y]) std::cout << v;
        }
        std::cout << '\n';
        return;
    }
    // 참조로 후보를 순회한다. 각 열에서 같은 높이가 이미 이전 행에 등장했는지 검사한다.
    for (const Row& candidate : options[r]) {
        bool ok = true;
        for (int c = 0; c < 5; ++c)
            for (int y = 0; y < r; ++y)
                if (grid[y][c] == candidate[c]) ok = false;
        // 열 중복이 없으면 다음 행을 탐색한다. grid[r]은 다음 후보로 덮어쓰므로 별도의 배열 원복은 필요 없다.
        if (ok) { grid[r] = candidate; search(r+1); }
    }
}
// 1,2,3,4,5부터 시작하여 next_permutation으로 모든 120개 순열을 사전 순으로 만든다.
int main() {
    Row row{1,2,3,4,5};
    do {
        // 순서를 뒤집은 행으로 오른쪽 가시성을 계산한다. 각 행의 좌우 단서에 맞는 순열만 옵션에 기록한다.
        Row reversed = row;
        std::reverse(reversed.begin(), reversed.end());
        for (int r = 0; r < 5; ++r)
            if ((!leftClue[r] || visible(row) == leftClue[r]) &&
                (!rightClue[r] || visible(reversed) == rightClue[r]))
                options[r].push_back(row);
    } while (std::next_permutation(row.begin(),row.end()));
    search(0);
}
