#include <iostream>
#include <string>
const std::string board[] = {"S.....","..#1..",".2....","...#..","...3..","G4...."};
const int dy[] = {0,1,0,-1}, dx[] = {1,0,-1,0};
bool used[6][6]{};
int target = 0, best = 100;
std::string path, winner;

void walk(int r, int c, char next, int last, int turns) {
    if (turns >= best) return;
    if (board[r][c] == 'G') {
        if (int(path.size())+1 == target && next == '5') {
            best = turns;
            winner = path;
        }
        return;
    }
    for (int d=0; d<4; ++d) {
        int y = r+dy[d], x = c+dx[d];
        if (y<0 || y>=6 || x<0 || x>=6 || used[y][x]) continue;
        char cell = board[y][x];
        bool gate = cell >= '1' && cell <= '4';
        if (cell == '#' || (gate && cell != next)) continue;
        used[y][x] = true;
        path.push_back("RDLU"[d]);
        walk(y,x,next+gate,d,turns+(last>=0 && d!=last));
        path.pop_back();
        used[y][x] = false;
    }
}
int main() {
    for (const auto& row : board) for (char c : row) target += c != '#';
    used[0][0] = true;
    walk(0,0,'1',-1,0);
    if (winner.empty()) std::cout << "NO SOLUTION\n";
    else std::cout << best << ' ' << winner << '\n';
}
