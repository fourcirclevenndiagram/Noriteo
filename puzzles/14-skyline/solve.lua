local left, right, top = {0,2,2,0,0}, {0,3,2,0,2}, {3,0,0,0,2}
local grid, rows, cols = {}, {}, {}
for i=1,5 do grid[i], rows[i], cols[i] = {}, {}, {} end

local function visible(r,c,dr,dc)
  local high, count = 0, 0
  for _=1,5 do
    local h = grid[r][c]
    if h > high then high, count = h, count+1 end
    r,c = r+dr,c+dc
  end
  return count
end
local function search(pos)
  if pos == 25 then
    local out = {}
    for r=1,5 do out[r] = table.concat(grid[r]) end
    print(table.concat(out," "))
    return
  end
  local r,c = pos//5+1, pos%5+1
  for h=1,5 do
    if not rows[r][h] and not cols[c][h] then
      grid[r][c] = h
      if (c<5 or left[r]==0 or visible(r,1,0,1)==left[r])
        and (c<5 or right[r]==0 or visible(r,5,0,-1)==right[r])
        and (r<5 or top[c]==0 or visible(1,c,1,0)==top[c]) then
        rows[r][h],cols[c][h] = true,true
        search(pos+1)
        rows[r][h],cols[c][h] = nil,nil
      end
    end
  end
end
search(0)
