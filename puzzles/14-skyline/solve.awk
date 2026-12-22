# Generate each possible row once, then reject column duplicates.
# 스카이라인: 5×5 격자의 각 행과 열에 높이 1~5가 한 번씩 나오도록 배치하고, 방향별 가시 건물 개수 단서를 맞춘다.
function visible(s,    i,h,high,count) {
    # 지금까지 본 최대 높이보다 더 큰 건물은 앞선 건물에 가려지지 않는다. 가시 개수를 하나 증가시킨다.
    for (i=1; i<=5; i++) {
        h=substr(s,i,1)+0
        if (h>high) { high=h; count++ }
    }
    return count
}
# 중복 없는 1~5의 120개 순열을 문자열로 생성한다. 행마다 왼쪽/오른쪽 단서에 맞는 후보만 저장한다.
function generate(s,    i,r,rev) {
    # 아직 길이가 5 미만이면 index로 이미 쓴 숫자를 검사하고 없는 숫자만 뒤에 붙여 재귀한다.
    if (length(s)<5) {
        for (i=1; i<=5; i++) if (!index(s,i)) generate(s i)
        return
    }
    # 오른쪽 단서는 뒤집힌 행에서 계산한다. 0인 단서는 제약을 부과하지 않는다.
    for (i=5; i>=1; i--) rev=rev substr(s,i,1)
    for (r=1; r<=5; r++)
        if ((!L[r] || visible(s)==L[r]) && (!R[r] || visible(rev)==R[r]))
            options[r,++n[r]]=s
}
# 행 순서로 후보를 배치하는 백트래킹이다. used[c,h]는 열 c에서 높이 h의 기존 사용 여부다.
function search(r,    k,c,s,i,col) {
    # 다섯 행을 다 배치하면 위쪽 단서가 지정된 열을 검사한다.
    if (r==6) {
        for (c=1; c<=5; c++) if (T[c]) {
            col=""
            for (i=1; i<=5; i++) col=col substr(row[i],c,1)
            if (visible(col)!=T[c]) return
        }
        print row[1],row[2],row[3],row[4],row[5]
        return
    }
    for (k=1; k<=n[r]; k++) {
        s=options[r,k]
        # 현재 행을 배치하기 전 모든 열에서 해당 높이가 이미 사용되었는지 확인한다.
        for (c=1; c<=5; c++) if (used[c,substr(s,c,1)]) break
        if (c<=5) continue
        # 선택한 행을 기록하고 열별 사용 높이를 표시한다. 재귀 결과와 관계없이 표시를 복원한다.
        row[r]=s
        for (c=1; c<=5; c++) used[c,substr(s,c,1)]=1
        search(r+1)
        for (c=1; c<=5; c++) used[c,substr(s,c,1)]=0
    }
}
# 좌, 우, 상 방향의 단서 배열을 만들고 행 후보 생성 후 탐색을 시작한다.
BEGIN {
    split("0 2 2 0 0",L); split("0 3 2 0 2",R); split("3 0 0 0 2",T)
    generate(""); search(1)
}
