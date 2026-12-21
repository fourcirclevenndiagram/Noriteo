#include <array>
#include <iostream>
#include <vector>

struct Box { int weight, value; bool priority, chilled; };
constexpr std::array<Box,12> boxes{{
    {6,13,false,false}, {4,8,false,true}, {8,18,true,false},
    {5,11,false,false}, {3,6,false,true}, {7,17,true,false},
    {2,4,false,true}, {9,20,true,false}, {4,10,false,false},
    {6,14,false,false}, {5,12,false,false}, {3,7,false,true}
}};

struct Result { int value=-1, weight=0; std::vector<int> ids; };

void choose(int pos,int weight,int value,bool priority,bool chilled,
            std::vector<int>& selected,Result& best) {
    if(weight>20) return;
    if(selected.size()==4) {
        if(priority && chilled && value>best.value)
            best={value,weight,selected};
        return;
    }
    if (static_cast<int>(boxes.size())-pos < 4-static_cast<int>(selected.size())) return;
    for(int i=pos;i<static_cast<int>(boxes.size());++i) {
        const auto& b=boxes[i];
        selected.push_back(i);
        choose(i+1,weight+b.weight,value+b.value,priority||b.priority,
               chilled||b.chilled,selected,best);
        selected.pop_back();
    }
}

int main() {
    Result best;
    std::vector<int> selected;
    choose(0,0,0,false,false,selected,best);
    if(best.value<0) { std::cout<<"NO SOLUTION\n"; return 0; }
    std::cout<<best.value<<" "<<best.weight;
    for(int i:best.ids) std::cout<<" "<<char('A'+i);
    std::cout<<'\n';
}
