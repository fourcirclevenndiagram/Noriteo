// Night Circuit: B~G 순열을 전부 열거하고 제약을 만족하는 A 왕복 경로의 비용을 비교한다.
#include <algorithm>
#include <iostream>
#include <string>
int main() {
    // 출발 문자와 도착 문자를 A 기준 0~6 인덱스로 바꿔 비대칭 비용 행렬을 읽는다.
    const int cost[7][7] = {
        {0,9,2,14,8,2,5},
    {5,0,5,4,2,12,13},
    {10,7,0,7,16,7,16},
    {13,6,13,0,11,9,11},
    {6,4,12,4,0,6,15},
    {15,2,17,4,4,0,16},
    {3,12,12,12,11,6,0}
    };
    int best = 100000;
    // A를 양 끝에 고정하면 중간 6개 정점의 순열만 조사하면 된다.
    std::string middle = "BCDEFG", winner;
    do {
        // 문자 위치로 B가 E보다 먼저인지, F가 D보다 먼저인지 확인한다.
        if (middle.find('B') > middle.find('E')) continue;
        if (middle.find('F') > middle.find('D')) continue;
        // npos는 문자열을 찾지 못했다는 뜻이다. C와 G가 이웃하는 순열을 버린다.
        if (middle.find("CG") != std::string::npos ||
            middle.find("GC") != std::string::npos) continue;
        const std::string route = "A" + middle + "A";
        int total = 0;
        // 현재 문자와 이전 문자 사이 비용을 7개 연결에 대해 합산한다.
        for (int i = 1; i < 8; ++i)
            total += cost[route[i-1]-'A'][route[i]-'A'];
        if (total < best) { best = total; winner = route; }
    // 정렬된 BCDEFG부터 사전순 다음 순열로 진행하여 모든 경우를 한 번씩 검사한다.
    } while (std::next_permutation(middle.begin(),middle.end()));
    std::cout << best << ' ' << winner << '\n';
}
