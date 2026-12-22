-- Last Patrol: 체크포인트 순서와 전체 칸 방문을 만족하는 최소 회전 경로를 탐색한다.
local board = {"S.....","..#1..",".2....","...#..","...3..","G4...."}
local steps = {{0,1,"R"},{1,0,"D"},{0,-1,"L"},{-1,0,"U"}}
-- 문자열을 이어 붙이고 gsub로 벽을 제거해 방문해야 할 칸 수를 구한다.
local size = #(table.concat(board):gsub("#",""))
local used = {[1]=true}
local best,winner = math.huge,nil

-- gate는 다음 숫자, path는 방향 문자열, turns는 누적 회전이다. Lua 좌표는 1부터 쓴다.
local function walk(r,c,gate,path,turns)
  -- 최적 회전 이상이면 남은 이동으로 개선되지 않으므로 가지치기한다.
  if turns >= best then return end
  -- G에 도착하면 방향 문자열 길이+1이 전체 칸 수이며 gate=5인지 확인한다.
  if board[r]:sub(c,c) == "G" then
    if #path+1==size and gate==5 then best,winner = turns,path end
    return
  end
  for _,step in ipairs(steps) do
    local y,x,d = r+step[1],c+step[2],step[3]
    -- 2차원 좌표를 1 기반 일차원 키로 만들어 used에서 방문 여부를 검사한다.
    local id = (y-1)*6 + x
    if y>=1 and y<=6 and x>=1 and x<=6 and not used[id] then
      local cell = board[y]:sub(x,x)
      -- tonumber는 숫자 칸에서 번호, 그 외에는 nil을 반환한다. 현재 체크포인트와 일치해야 진입한다.
      local checkpoint = tonumber(cell)
      if cell ~= "#" and (not checkpoint or checkpoint==gate) then
        -- 이전 방향 문자가 다를 때 1회 회전한다. 재귀 복귀 후 used[id]=nil로 방문 표시를 지운다.
        local bend = (#path>0 and path:sub(-1)~=d) and 1 or 0
        used[id] = true
        walk(y,x,gate+(checkpoint and 1 or 0),path..d,turns+bend)
        used[id] = nil
      end
    end
  end
end
walk(1,1,1,"",0)
print(winner and (best.." "..winner) or "NO SOLUTION")
