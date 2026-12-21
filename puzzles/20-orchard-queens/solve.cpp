#include <array>
#include <iostream>
#include <string>
const std::array<std::string,8> region{
    "DDDEEHHH", "DDDEEHHH", "GGGAHHHH", "GGAAAHFF",
    "GAAAAFFF", "AAAAAFFB", "AAACCCBB", "ACCCCCCB"
};
std::array<bool,8> column{}, area{};
std::array<bool,15> up{}, down{};
void search(int row, const std::string& path) {
    if (row == 8) {
        std::cout << path << '\n';
        return;
    }
    for (int c=0; c<8; ++c) {
        int a = region[row][c]-'A', u = row+c, d = row-c+7;
        if (column[c] || area[a] || up[u] || down[d]) continue;
        column[c] = area[a] = up[u] = down[d] = true;
        search(row+1, path + char('1'+c));
        column[c] = area[a] = up[u] = down[d] = false;
    }
}
int main() { search(0,""); }
