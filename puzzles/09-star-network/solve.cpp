// 별 네트워크: 양의 가중치를 가진 양방향 그래프에서 A에서 G까지 최소 비용 경로를 다익스트라 알고리즘으로 구한다.
#include <array>
#include <iostream>
#include <queue>
#include <string>
#include <tuple>
#include <vector>
int main(){
    // 간선 튜플은 출발 정점, 도착 정점, 이동 비용이다. 정점 번호 0~6을 문자 A~G에 대응시킨다.
    using Edge=std::tuple<int,int,int>;
    const Edge edges[]={{0,1,4},{0,2,2},{0,3,8},{1,2,1},{1,4,7},{2,3,3},
        {2,4,6},{3,4,2},{3,5,5},{4,5,1},{4,6,4},{5,6,2}};
    // 인접 리스트는 각 정점에서 한 번에 갈 수 있는 이웃과 비용 쌍의 목록을 저장한다.
    std::array<std::vector<std::pair<int,int>>,7> g;
    for(auto [a,b,w]:edges){g[a].emplace_back(b,w);g[b].emplace_back(a,w);}
    // 우선순위 큐의 튜플은 (비용, 현재 정점, 경로 문자열)이다. greater로 최소 비용이 먼저 나온다.
    using State=std::tuple<int,int,std::string>;
    std::priority_queue<State,std::vector<State>,std::greater<State>> q;
    // 모든 최단 거리를 큰 값으로 두고 출발점만 0으로 초기화한다.
    std::array<int,7> dist;dist.fill(1000000);dist[0]=0;q.emplace(0,0,"A");
    while(!q.empty()){
        auto [cost,u,path]=q.top();q.pop();
        // 큐에 예전의 더 큰 비용 상태가 남아 있을 수 있으므로 최신 최단 거리와 다르면 건너뛴다.
        if(cost!=dist[u])continue;
        // 목적지 G가 최소 비용으로 꺼내진 순간 경로가 확정된다(가중치가 음수가 아니므로).
        if(u==6){std::cout<<cost<<" "<<path<<"\n";return 0;}
        // 완화(relaxation): 이웃까지 기존보다 싼 경로를 찾으면 거리와 경로를 갱신하고 큐에 넣는다.
        for(auto [v,w]:g[u])if(cost+w<dist[v]){
            dist[v]=cost+w;q.emplace(cost+w,v,path+char('A'+v));
        }
    }
    std::cout<<"NO PATH\n";
}
