local minutes = {1,3,6,8,12,16}
local banned = {[9]=true, [6]=true, [48]=true} -- AD, BC, EF
local memo = {}
local function solve(far, back)
  if far == 63 then return 0,1 end
  local key = far*2+back
  if memo[key] then return table.unpack(memo[key]) end
  local best,count = math.huge,0
  for i=0,5 do
    if ((far >> i) & 1) == back then
      local first = back==1 and i or i+1
      local last = back==1 and i or 5
      for j=first,last do
        local group = (1<<i) | (1<<j)
        if not banned[group] and (back==1 or (far & (1<<j))==0) then
          local rest,ways = solve(far ~ group, 1-back)
          local cost = rest+minutes[j+1]
          if cost < best then best,count = cost,ways
          elseif cost == best then count = count+ways end
        end
      end
    end
  end
  memo[key] = {best,count}
  return best,count
end
local time,count = solve(0,0)
print(time.." "..count)
