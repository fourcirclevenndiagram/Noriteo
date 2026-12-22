// 얼음 금고: 방향 한 번 선택마다 벽까지 미끄러지고 보석을 모아 목표에 도달하는 최소 횟수를 BFS로 탐색한다.
#include <iostream>
#include <queue>
#include <string>

// pos는 일차원 보드 인덱스이며 gems는 3비트 수집 상태, path는 이동 방향 문자열이다.
struct State { int pos, gems; std::string path; };
int main() {
    // 연속된 문자열 리터럴이 컴파일 시 하나로 연결된다. 9×9 보드는 벽으로 둘러싸여 있다.
    const std::string board =
        "#########" "#S..#..##" "###...c##" "#....a#.#" "##......#"
        "##.b.#.##" "##......#" "##.#...G#" "#########";
    // 평탄화된 폭 9 보드에서 +1,+9,-1,-9는 각각 R,D,L,U다. 각 위치×8 보석 조합을 기록한다.
    const int delta[] = {1,9,-1,-9};
    bool seen[81][8]{};
    std::queue<State> states;
    states.push({10,0,""});
    seen[10][0] = true;
    // std::queue는 선입선출이므로 경로 길이가 증가하는 순서로 상태를 검사한다.
    while (!states.empty()) {
        auto [start, mask, path] = states.front();
        states.pop();
        // 세 보석 마스크(7)를 모두 보유한 채 G에 정지하는 경우만 성공으로 처리한다.
        if (board[start] == 'G' && mask == 7) {
            std::cout << path.size() << ' ' << path << '\n';
            return 0;
        }
        for (int d = 0; d < 4; ++d) {
            int pos = start, next = mask;
            // 벽 앞까지 계속 이동하는 동안 보석을 획득한다. 중간 칸의 이동은 횟수에 넣지 않는다.
            while (board[pos + delta[d]] != '#') {
                pos += delta[d];
                const char tile = board[pos];
                if (tile >= 'a' && tile <= 'c') next |= 1 << (tile - 'a');
            }
            // 정지 위치와 수집한 보석 조합이 처음 나타나면 방문 처리한 뒤 이동 방향을 경로에 붙여 큐에 넣는다.
            if (!seen[pos][next]) {
                seen[pos][next] = true;
                states.push({pos, next, path + "RDLU"[d]});
            }
        }
    }
    std::cout << "NO SOLUTION\n";
}
