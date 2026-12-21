#include <array>
#include <iostream>
#include <string>
struct Result{int score=-1;std::string path;};
int main(){
    const int grid[5][5]={{4,8,1,3,5},{3,2,9,2,4},{7,1,6,8,2},{2,5,4,3,9},{6,2,7,1,5}};
    // Memoized recursion from goal to start.
    std::array<std::array<Result,5>,5> cache{};
    auto solve=[&](auto&& self,int r,int c)->Result{
        auto &res=cache[r][c];if(res.score>=0)return res;
        if(!r&&!c)return res={grid[0][0],""};
        if(r){auto up=self(self,r-1,c);res={up.score+grid[r][c],up.path+"D"};}
        if(c){auto left=self(self,r,c-1);if(left.score+grid[r][c]>res.score)
            res={left.score+grid[r][c],left.path+"R"};}
        return res;
    };
    auto best=solve(solve,4,4);std::cout<<best.score<<" "<<best.path<<"\n";
}
