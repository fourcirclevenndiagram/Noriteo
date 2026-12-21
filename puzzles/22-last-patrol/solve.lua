local board = {"S.....","..#1..",".2....","...#..","...3..","G4...."}
local steps = {{0,1,"R"},{1,0,"D"},{0,-1,"L"},{-1,0,"U"}}
local size = #(table.concat(board):gsub("#",""))
local used = {[1]=true}
local best,winner = math.huge,nil

local function walk(r,c,gate,path,turns)
  if turns >= best then return end
  if board[r]:sub(c,c) == "G" then
    if #path+1==size and gate==5 then best,winner = turns,path end
    return
  end
  for _,step in ipairs(steps) do
    local y,x,d = r+step[1],c+step[2],step[3]
    local id = (y-1)*6 + x
    if y>=1 and y<=6 and x>=1 and x<=6 and not used[id] then
      local cell = board[y]:sub(x,x)
      local checkpoint = tonumber(cell)
      if cell ~= "#" and (not checkpoint or checkpoint==gate) then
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
