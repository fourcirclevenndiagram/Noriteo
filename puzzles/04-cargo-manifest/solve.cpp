// [화물 적재] 재귀 백트래킹으로 4개 화물 조합을 구성하고, 조건을 만족하는 최고의 가치를 찾는다.
#include <array>
#include <iostream>
#include <vector>

// Box 구조체는 화물 한 개의 무게, 가치, 우선·냉장 여부를 하나로 묶는다. constexpr 배열은 고정 데이터다.
struct Box { int weight, value; bool priority, chilled; };
constexpr std::array<Box,12> boxes{{
    {6,13,false,false}, {4,8,false,true}, {8,18,true,false},
    {5,11,false,false}, {3,6,false,true}, {7,17,true,false},
    {2,4,false,true}, {9,20,true,false}, {4,10,false,false},
    {6,14,false,false}, {5,12,false,false}, {3,7,false,true}
}};

// Result에는 최고 가치, 그때의 무게, 선택한 화물의 인덱스 목록이 들어 있다.
struct Result { int value=-1, weight=0; std::vector<int> ids; };

// pos는 다음에 고려할 인덱스, 나머지 인수는 현재 선택의 누적 정보다. 참조(&)로 목록과 최적 결과를 공유한다.
void choose(int pos,int weight,int value,bool priority,bool chilled,
            std::vector<int>& selected,Result& best) {
    // 모든 화물의 무게가 양수이므로 이미 제한을 초과한 가지에는 추가 탐색이 불필요하다.
    if(weight>20) return;
    // 정확히 4개를 선택한 시점에 두 필수 종류가 모두 있는지 검사하고 최댓값을 갱신한다.
    if(selected.size()==4) {
        if(priority && chilled && value>best.value)
            best={value,weight,selected};
        return;
    }
    // 남은 화물 수보다 추가로 선택해야 하는 수가 많으면 완성 불가능하므로 가지치기한다.
    if (static_cast<int>(boxes.size())-pos < 4-static_cast<int>(selected.size())) return;
    // 다음 선택을 i+1부터 시작하면 같은 화물의 중복 선택과 조합 순서 중복을 방지한다.
    for(int i=pos;i<static_cast<int>(boxes.size());++i) {
        const auto& b=boxes[i];
        selected.push_back(i);
        // 새 화물의 무게와 가치를 더하며, 이미 조건을 충족했다면 논리 OR로 계속 그 사실을 전달한다.
        choose(i+1,weight+b.weight,value+b.value,priority||b.priority,
               chilled||b.chilled,selected,best);
        // 재귀에서 돌아온 뒤 선택 목록의 마지막 원소를 삭제하여 다음 후보를 탐색할 수 있게 한다.
        selected.pop_back();
    }
}

int main() {
    Result best;
    std::vector<int> selected;
    // 초기 상태는 선택 0개, 합 0, 두 종류 모두 없음이다. 완성 결과를 확인해 출력한다.
    choose(0,0,0,false,false,selected,best);
    if(best.value<0) { std::cout<<"NO SOLUTION\n"; return 0; }
    std::cout<<best.value<<" "<<best.weight;
    for(int i:best.ids) std::cout<<" "<<char('A'+i);
    std::cout<<'\n';
}
