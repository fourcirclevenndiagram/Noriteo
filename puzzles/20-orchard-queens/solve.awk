# Orchard Queens: 8×8 격자에 퀸을 한 줄에 하나씩 놓되 열·대각선·영역 충돌을 피하는 백트래킹이다.
# Keep four independent sets for columns, diagonals and regions.
# r은 현재 행(1~8), path는 열 번호 문자열이다. 공백으로 분리한 추가 인자는 지역 변수로 쓰인다.
function search(r,path,    c,g,u,d) {
    # 8개 행을 모두 채운 완성 경로를 출력한다.
    if (r==9) {print path; return}
    for (c=1; c<=8; c++) {
        # 격자 문자열의 c번째 영역 문자를 읽는다. 같은 대각선이면 r+c 또는 r-c 값이 같다.
        g=substr(region[r],c,1)
        u=r+c; d=r-c
        # 열, 영역, 두 방향 대각선 중 하나라도 사용 중이면 후보를 버린다.
        if (col[c] || area[g] || up[u] || down[d]) continue
        # 배열에 방문 표시 → 다음 행 재귀 호출 → 표시 해제 순서가 백트래킹의 핵심이다.
        col[c]=area[g]=up[u]=down[d]=1
        search(r+1,path c)
        col[c]=area[g]=up[u]=down[d]=0
    }
}
BEGIN {
    # 영역 지도를 공백 기준으로 8행으로 나눈다.
    split("DDDEEHHH DDDEEHHH GGGAHHHH GGAAAHFF GAAAAFFF AAAAAFFB AAACCCBB ACCCCCCB",region)
    search(1,"")
}
