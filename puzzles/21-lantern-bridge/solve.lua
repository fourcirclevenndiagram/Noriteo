-- Lantern Bridge: 6명의 위치와 랜턴 방향을 저장해 최소 시간과 최적 이동 순서 개수를 계산하는 DP이다.
local minutes = {1,3,6,8,12,16}
-- 2진 비트 집합 9(AD), 6(BC), 48(EF)은 금지 쌍이다.
local banned = {[9]=true, [6]=true, [48]=true} -- AD, BC, EF
local memo = {}
-- far의 1비트는 건너편 사람, back은 복귀(1) 또는 전진(0)이다.
local function solve(far, back)
  -- 모든 6비트가 켜지면 성공이며 남은 시간 0, 방법 1이다.
  if far == 63 then return 0,1 end
  -- far*2+back으로 상태를 구분하고 table.unpack으로 저장된 두 반환값을 읽는다.
  local key = far*2+back
  if memo[key] then return table.unpack(memo[key]) end
  local best,count = math.huge,0
  for i=0,5 do
    -- 방향에 맞는 쪽의 사람을 선택한다. 복귀는 한 명(i=j), 전진은 i<j인 쌍을 사용한다.
    if ((far >> i) & 1) == back then
      local first = back==1 and i or i+1
      local last = back==1 and i or 5
      for j=first,last do
        local group = (1<<i) | (1<<j)
        if not banned[group] and (back==1 or (far & (1<<j))==0) then
          -- ~는 XOR로 이동 집합의 위치를 바꾸고 방향도 1-back으로 뒤집는다.
          local rest,ways = solve(far ~ group, 1-back)
          -- 이동 시간은 느린 사람 j의 시간이다. 인덱스 j는 0 기반이므로 Lua 배열에서 j+1로 접근한다.
          local cost = rest+minutes[j+1]
          if cost < best then best,count = cost,ways
          elseif cost == best then count = count+ways end
        end
      end
    end
  end
  -- 최소 비용에 대한 방법 수를 함께 저장하고 재사용한다.
  memo[key] = {best,count}
  return best,count
end
local time,count = solve(0,0)
print(time.." "..count)
