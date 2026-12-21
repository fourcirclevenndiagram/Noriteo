local cells = {6,7,8,16,19,22,26,29,30,34,41,44}
local back = {1,1,1,1,0,0,1,0,1,1,1,1}
local id = {}
for i,pos in ipairs(cells) do id[pos] = i end
local dy,dx = {0,1,0,-1},{1,0,-1,0}
local function trace(mask)
  local r,c,d,lit = 0,0,0,0
  local seen = {}
  while r>=0 and c>=0 and r<7 and c<7 do
    local pos = r*7+c
    local key = pos*4+d
    if seen[key] then return false end
    seen[key] = true
    if pos == 18 then lit = lit | 1 end
    if pos == 46 then lit = lit | 2 end
    local i = id[pos]
    if i then
      local slope = back[i] ~ ((mask >> (i-1)) & 1)
      d = d ~ (slope == 1 and 1 or 3)
    end
    r,c = r+dy[d+1],c+dx[d+1]
  end
  return r==6 and c==7 and lit==3
end
local best
for mask=0,4095 do
  local ids = {}
  for i=1,12 do
    if mask & (1<<(i-1)) ~= 0 then ids[#ids+1] = i end
  end
  if (not best or #ids < #best) and trace(mask) then best = ids end
end
print(best and (#best.." "..table.concat(best," ")) or "NO SOLUTION")
