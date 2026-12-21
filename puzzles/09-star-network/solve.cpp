#include <array>
#include <iostream>
#include <queue>
#include <string>
#include <tuple>
#include <vector>
int main(){
    using Edge=std::tuple<int,int,int>;
    const Edge edges[]={{0,1,4},{0,2,2},{0,3,8},{1,2,1},{1,4,7},{2,3,3},
        {2,4,6},{3,4,2},{3,5,5},{4,5,1},{4,6,4},{5,6,2}};
    std::array<std::vector<std::pair<int,int>>,7> g;
    for(auto [a,b,w]:edges){g[a].emplace_back(b,w);g[b].emplace_back(a,w);}
    using State=std::tuple<int,int,std::string>;
    std::priority_queue<State,std::vector<State>,std::greater<State>> q;
    std::array<int,7> dist;dist.fill(1000000);dist[0]=0;q.emplace(0,0,"A");
    while(!q.empty()){
        auto [cost,u,path]=q.top();q.pop();
        if(cost!=dist[u])continue;
        if(u==6){std::cout<<cost<<" "<<path<<"\n";return 0;}
        for(auto [v,w]:g[u])if(cost+w<dist[v]){
            dist[v]=cost+w;q.emplace(cost+w,v,path+char('A'+v));
        }
    }
    std::cout<<"NO PATH\n";
}
