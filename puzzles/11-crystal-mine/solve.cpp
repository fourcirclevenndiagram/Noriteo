// 수정 광산: 시작점에서 목표까지 오른쪽/아래로 움직일 때 최대 합 경로를 메모이제이션 재귀로 찾는다.
#include <array>
#include <iostream>
#include <string>
// 각 부분 문제는 최대 점수와 경로를 반환한다. 점수 -1은 아직 계산하지 않은 상태를 뜻한다.
struct Result{int score=-1;std::string path;};
int main(){
    const int grid[5][5]={{4,8,1,3,5},{3,2,9,2,4},{7,1,6,8,2},{2,5,4,3,9},{6,2,7,1,5}};
    // Memoized recursion from goal to start.
    // cache는 5×5 칸마다 결과를 저장하는 DP 테이블이다.
    std::array<std::array<Result,5>,5> cache{};
    // 람다의 self 매개변수를 통해 자기 자신을 호출하는 재귀를 구현한다(일반 람다 이름을 직접 재귀하지 않음).
    auto solve=[&](auto&& self,int r,int c)->Result{
        // 참조로 캐시 칸에 접근하고 계산된 값이면 즉시 반환하여 중복 재귀를 없앤다.
        auto &res=cache[r][c];if(res.score>=0)return res;
        // 시작 칸은 이동 경로가 없고 현재 수정 값만 가진다.
        if(!r&&!c)return res={grid[0][0],""};
        // 목표 칸으로 들어오는 두 가능한 방향(위, 왼쪽) 중 더 큰 합을 선택한다. 동점일 때 위가 유지된다.
        if(r){auto up=self(self,r-1,c);res={up.score+grid[r][c],up.path+"D"};}
        if(c){auto left=self(self,r,c-1);if(left.score+grid[r][c]>res.score)
            res={left.score+grid[r][c],left.path+"R"};}
        return res;
    };
    // 마지막 칸의 최적 해를 구하면 그 과정에서 필요한 부분 문제가 재귀적으로 계산된다.
    auto best=solve(solve,4,4);std::cout<<best.score<<" "<<best.path<<"\n";
}
