-- Lua: dynamic programming on a directed acyclic grid.
-- 수정 광산: 오른쪽/아래로만 이동하는 경로에서 수정 합의 최댓값을 동적 계획법으로 구한다.
local g={{4,8,1,3,5},{3,2,9,2,4},{7,1,6,8,2},{2,5,4,3,9},{6,2,7,1,5}}
-- Lua의 테이블로 칸별 합과 경로를 저장한다. 인덱스는 1부터 시작한다.
local dp,path={},{}
for r=1,5 do
  dp[r],path[r]={},{}
  -- 행 우선 순회로 의존하는 칸(위, 왼쪽)을 먼저 계산한다. 시작점은 자신의 점수와 빈 경로이다.
  for c=1,5 do
    if r==1 and c==1 then
      -- 이전 칸까지의 점수에 현재 수정 값을 더하고 .. 연산으로 이동 경로를 이어 붙인다.
      dp[r][c],path[r][c]=g[r][c],""
    else
      -- 단락 평가로 경계를 보호하면서 위 칸 점수가 더 크거나 같으면 위쪽에서 오는 최적 경로를 선택한다.
      local up=r>1 and (c==1 or dp[r-1][c]>=dp[r][c-1])
      -- and/or 조합은 이 경우 삼항 연산처럼 작동한다. 선택된 이전 좌표를 계산한다.
      local y,x=r-(up and 1 or 0),c-(up and 0 or 1)
      dp[r][c]=dp[y][x]+g[r][c]
      path[r][c]=path[y][x]..(up and "D" or "R")
    end
  end
end
-- string.format으로 마지막 칸의 최대 점수와 최적 경로를 출력한다.
print(string.format("%d %s",dp[5][5],path[5][5]))
