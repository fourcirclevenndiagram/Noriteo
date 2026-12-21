#include <array>
#include <iostream>
#include <string>
int main(){
    const std::array<int,5> lengths{3,2,3,2,3};
    const std::array<std::string,5> clues{"1","31","111","13","1"};
    std::array<unsigned,5> rows{};
    auto check=[&](){
        for(int c=0;c<5;c++){
            std::string got;int run=0;
            for(int r=0;r<=5;r++){
                if(r<5&&(rows[r]&(1u<<c)))++run;
                else if(run){got+=char('0'+run);run=0;}
            }
            if(got!=clues[c])return false;
        }
        return true;
    };
    auto search=[&](auto&& self,int r)->void{
        if(r==5){
            if(check()){for(int y=0;y<5;y++){if(y)std::cout<<" ";for(int x=0;x<5;x++)std::cout<<((rows[y]>>x)&1u);}std::cout<<"\n";}
            return;
        }
        for(int s=0;s<=5-lengths[r];s++){
            rows[r]=((1u<<lengths[r])-1u)<<s;self(self,r+1);
        }
    };
    search(search,0);
}
