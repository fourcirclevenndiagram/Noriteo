#include <iostream>
#include <queue>
#include <string>

struct State { int pos, gems; std::string path; };
int main() {
    const std::string board =
        "#########" "#S..#..##" "###...c##" "#....a#.#" "##......#"
        "##.b.#.##" "##......#" "##.#...G#" "#########";
    const int delta[] = {1,9,-1,-9};
    bool seen[81][8]{};
    std::queue<State> states;
    states.push({10,0,""});
    seen[10][0] = true;
    while (!states.empty()) {
        auto [start, mask, path] = states.front();
        states.pop();
        if (board[start] == 'G' && mask == 7) {
            std::cout << path.size() << ' ' << path << '\n';
            return 0;
        }
        for (int d = 0; d < 4; ++d) {
            int pos = start, next = mask;
            while (board[pos + delta[d]] != '#') {
                pos += delta[d];
                const char tile = board[pos];
                if (tile >= 'a' && tile <= 'c') next |= 1 << (tile - 'a');
            }
            if (!seen[pos][next]) {
                seen[pos][next] = true;
                states.push({pos, next, path + "RDLU"[d]});
            }
        }
    }
    std::cout << "NO SOLUTION\n";
}
