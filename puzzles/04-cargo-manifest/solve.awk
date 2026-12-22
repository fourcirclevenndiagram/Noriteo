# Enumerate sorted four-element combinations (495 possibilities).
# [화물 적재] 12개 화물 중 정확히 4개를 뽑아 조건을 지키면서 가치 합을 최대화한다.
BEGIN {
    # split을 이용해 공백 구분 숫자들을 1번부터 시작하는 배열에 저장한다.
    n=split("6 4 8 5 3 7 2 9 4 6 5 3", weight, " ")
    split("13 8 18 11 6 17 4 20 10 14 12 7", value, " ")
    # priority와 chilled는 해당 종류의 화물 번호를 키로 가지는 연관 배열이다.
    priority[3]=1; priority[6]=1; priority[8]=1
    chilled[2]=1; chilled[5]=1; chilled[7]=1; chilled[12]=1
    best=-1
    # a<b<c<d가 되도록 중첩 반복문을 구성하면 순서만 다른 같은 조합을 반복하지 않는다.
    for (a=1;a<=n;a++)
        for (b=a+1;b<=n;b++)
            for (c=b+1;c<=n;c++)
                for (d=c+1;d<=n;d++) {
                    # 선택한 화물의 무게와 필수 종류 조건을 검사한다. in 연산자는 연관 배열에 키가 있는지 확인한다.
                    w=weight[a]+weight[b]+weight[c]+weight[d]
                    if (w>20) continue
                    if (!(a in priority || b in priority || c in priority || d in priority)) continue
                    if (!(a in chilled || b in chilled || c in chilled || d in chilled)) continue
                    # 유효한 조합의 가격 합을 계산하고 현재 최고 가치보다 높을 때만 갱신한다.
                    v=value[a]+value[b]+value[c]+value[d]
                    if (v>best) {
                        best=v; best_weight=w
                        # 문자 코드 65는 A다. 64+번호를 %c로 변환하여 선택한 화물의 이름을 출력용으로 저장한다.
                        ids=sprintf("%c %c %c %c",64+a,64+b,64+c,64+d)
                    }
                }
    # best가 음수인 채로 끝난 경우는 조건을 모두 만족하는 조합이 없다는 뜻이다.
    if (best<0) print "NO SOLUTION"
    else print best,best_weight,ids
}
