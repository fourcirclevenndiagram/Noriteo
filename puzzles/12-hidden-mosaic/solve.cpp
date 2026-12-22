// 숨은 모자이크: 한 행에 지정 길이의 1 블록 하나를 놓아 모든 열의 연속 길이 단서를 만족하는 배치를 찾는다.
#include <array>
#include <iostream>
#include <string>
int main(){
    // 각 행의 블록 길이 및 각 열의 단서를 저장한다. 행 상태는 5비트 정수로 표현한다.
    const std::array<int,5> lengths{3,2,3,2,3};
    const std::array<std::string,5> clues{"1","31","111","13","1"};
    std::array<unsigned,5> rows{};
    // 람다에서 외부 배열을 참조 캡처하여 한 개의 완성된 모자이크 열 단서를 검사한다.
    auto check=[&](){
        for(int c=0;c<5;c++){
            std::string got;int run=0;
            // 보드 밖 r=5를 가상 0으로 취급하면 열 끝까지 이어진 1도 마지막 블록으로 기록된다.
            for(int r=0;r<=5;r++){
                if(r<5&&(rows[r]&(1u<<c)))++run;
                else if(run){got+=char('0'+run);run=0;}
            }
            // 하나라도 단서가 다르면 실패를 반환한다.
            if(got!=clues[c])return false;
        }
        return true;
    };
    // 자기 자신을 self 인자로 전달하는 재귀 람다. r은 지금 배치할 행이다.
    auto search=[&](auto&& self,int r)->void{
        // 행이 모두 채워진 경우에만 열 단서를 검사하고 정답을 출력한다.
        if(r==5){
            if(check()){for(int y=0;y<5;y++){if(y)std::cout<<" ";for(int x=0;x<5;x++)std::cout<<((rows[y]>>x)&1u);}std::cout<<"\n";}
            return;
        }
        // 길이만큼 낮은 비트를 1로 만들고 위치만큼 이동시킨 마스크로 각 행의 배치를 열거한다.
        for(int s=0;s<=5-lengths[r];s++){
            rows[r]=((1u<<lengths[r])-1u)<<s;self(self,r+1);
        }
    };
    search(search,0);
}
