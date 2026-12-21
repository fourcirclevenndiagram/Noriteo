-- Lua: dynamic programming on a directed acyclic grid.
local g={{4,8,1,3,5},{3,2,9,2,4},{7,1,6,8,2},{2,5,4,3,9},{6,2,7,1,5}}
local dp,path={},{}
for r=1,5 do
  dp[r],path[r]={},{}
  for c=1,5 do
    if r==1 and c==1 then
      dp[r][c],path[r][c]=g[r][c],""
    else
      local up=r>1 and (c==1 or dp[r-1][c]>=dp[r][c-1])
      local y,x=r-(up and 1 or 0),c-(up and 0 or 1)
      dp[r][c]=dp[y][x]+g[r][c]
      path[r][c]=path[y][x]..(up and "D" or "R")
    end
  end
end
print(string.format("%d %s",dp[5][5],path[5][5]))
