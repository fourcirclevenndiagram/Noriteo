#include <algorithm>
#include <array>
#include <iostream>
#include <vector>
using Row = std::array<int,5>;
const Row leftClue{0,2,2,0,0}, rightClue{0,3,2,0,2}, top{3,0,0,0,2};
std::vector<Row> options[5];
Row grid[5];
int visible(Row a) {
    int high = 0, count = 0;
    for (int x : a) if (x > high) { high = x; ++count; }
    return count;
}
void search(int r) {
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
    for (const Row& candidate : options[r]) {
        bool ok = true;
        for (int c = 0; c < 5; ++c)
            for (int y = 0; y < r; ++y)
                if (grid[y][c] == candidate[c]) ok = false;
        if (ok) { grid[r] = candidate; search(r+1); }
    }
}
int main() {
    Row row{1,2,3,4,5};
    do {
        Row reversed = row;
        std::reverse(reversed.begin(), reversed.end());
        for (int r = 0; r < 5; ++r)
            if ((!leftClue[r] || visible(row) == leftClue[r]) &&
                (!rightClue[r] || visible(reversed) == rightClue[r]))
                options[r].push_back(row);
    } while (std::next_permutation(row.begin(),row.end()));
    search(0);
}
