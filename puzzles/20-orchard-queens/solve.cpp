// Orchard Queens: 영역 지도에 제약을 추가한 8퀸 문제를 재귀 백트래킹으로 푼다.
#include <array>
#include <iostream>
#include <string>
// 각 행 문자열은 칸의 영역(A~H)을 표현한다.
const std::array<std::string,8> region{
    "DDDEEHHH", "DDDEEHHH", "GGGAHHHH", "GGAAAHFF",
    "GAAAAFFF", "AAAAAFFB", "AAACCCBB", "ACCCCCCB"
};
// 열과 영역은 8개, 대각선은 r+c 또는 r-c+7로 15개 구분 가능하다.
std::array<bool,8> column{}, area{};
std::array<bool,15> up{}, down{};
// row는 다음에 놓을 행, path는 선택한 열의 1 기반 번호 문자열이다.
void search(int row, const std::string& path) {
    if (row == 8) {
        std::cout << path << '\n';
        return;
    }
    for (int c=0; c<8; ++c) {
        // 현재 칸의 영역 인덱스와 두 대각선 인덱스를 계산한다.
        int a = region[row][c]-'A', u = row+c, d = row-c+7;
        // 이미 사용한 제약이 있다면 후보를 건너뛴다.
        if (column[c] || area[a] || up[u] || down[d]) continue;
        // 선택을 표시하고 다음 행을 탐색한 뒤 false로 복구한다. 이 과정으로 다른 선택을 시도할 수 있다.
        column[c] = area[a] = up[u] = down[d] = true;
        search(row+1, path + char('1'+c));
        column[c] = area[a] = up[u] = down[d] = false;
    }
}
int main() { search(0,""); }
