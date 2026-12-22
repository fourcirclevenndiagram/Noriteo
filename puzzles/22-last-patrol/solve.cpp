// Last Patrol: 해밀턴 경로에 체크포인트 순서 제약을 추가하고 방향 전환 수가 최소인 경로를 백트래킹으로 찾는다.
#include <iostream>
#include <string>
// S는 시작, G는 목표, #은 벽, 1~4는 체크포인트다. dy/dx는 RDLU 순서의 이동량이다.
const std::string board[] = {"S.....","..#1..",".2....","...#..","...3..","G4...."};
const int dy[] = {0,1,0,-1}, dx[] = {1,0,-1,0};
bool used[6][6]{};
int target = 0, best = 100;
std::string path, winner;

// 현재 좌표, 다음 체크포인트 문자, 이전 방향, 회전 수를 상태로 관리한다.
void walk(int r, int c, char next, int last, int turns) {
    // 이미 찾은 최적 회전 수 이상이면 이후 더 좋아질 수 없으므로 종료한다.
    if (turns >= best) return;
    // 목표에서 시작 칸을 포함한 방문 수와 모든 체크포인트의 통과 여부를 확인한다.
    if (board[r][c] == 'G') {
        if (int(path.size())+1 == target && next == '5') {
            best = turns;
            winner = path;
        }
        return;
    }
    for (int d=0; d<4; ++d) {
        int y = r+dy[d], x = c+dx[d];
        // 격자 바깥 혹은 방문한 칸을 제거하고, 벽 및 순서 제약도 검사한다.
        if (y<0 || y>=6 || x<0 || x>=6 || used[y][x]) continue;
        char cell = board[y][x];
        bool gate = cell >= '1' && cell <= '4';
        if (cell == '#' || (gate && cell != next)) continue;
        used[y][x] = true;
        // 경로 끝에 방향 문자를 추가하고, 체크포인트 방문 및 방향 변경을 반영하여 재귀 호출한다.
        path.push_back("RDLU"[d]);
        walk(y,x,next+gate,d,turns+(last>=0 && d!=last));
        // 재귀 복귀 시 경로 문자와 방문 표시를 제거해 다른 경로를 시도한다.
        path.pop_back();
        used[y][x] = false;
    }
}
int main() {
    // 벽을 제외한 전체 칸 수를 구해 완성 조건에 사용한다.
    for (const auto& row : board) for (char c : row) target += c != '#';
    used[0][0] = true;
    walk(0,0,'1',-1,0);
    if (winner.empty()) std::cout << "NO SOLUTION\n";
    else std::cout << best << ' ' << winner << '\n';
}
