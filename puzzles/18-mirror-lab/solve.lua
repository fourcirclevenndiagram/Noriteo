-- Mirror Lab: 거울 반전을 비트마스크로 표현하고 광선을 한 칸씩 추적하는 전수 탐색이다.
local cells = {6,7,8,16,19,22,26,29,30,34,41,44}
local back = {1,1,1,1,0,0,1,0,1,1,1,1}
-- 거울 위치를 키로 거울 배열 인덱스를 저장해 각 칸에서 빠르게 찾는다.
local id = {}
for i,pos in ipairs(cells) do id[pos] = i end
local dy,dx = {0,1,0,-1},{1,0,-1,0}
-- mask는 12개 거울의 뒤집기 여부다. 방향 번호는 0~3이지만 Lua 배열 접근은 1~4다.
local function trace(mask)
  local r,c,d,lit = 0,0,0,0
  local seen = {}
  while r>=0 and c>=0 and r<7 and c<7 do
    local pos = r*7+c
    -- 위치×4+방향으로 순환 여부를 확인한다. 같은 칸이라도 방향이 다르면 별도 상태다.
    local key = pos*4+d
    if seen[key] then return false end
    seen[key] = true
    -- 수정 두 개를 각각 비트 1과 2로 켜서 lit=3이면 둘 다 점등된 것이다.
    if pos == 18 then lit = lit | 1 end
    if pos == 46 then lit = lit | 2 end
    local i = id[pos]
    if i then
      -- ~는 비트 XOR이다. i-1 위치의 반전 비트로 기울기를 바꾸고 방향을 반사한다.
      local slope = back[i] ~ ((mask >> (i-1)) & 1)
      d = d ~ (slope == 1 and 1 or 3)
    end
    r,c = r+dy[d+1],c+dx[d+1]
  end
  -- 정해진 출구로 나갔고 두 수정에 닿은 경우만 참을 반환한다.
  return r==6 and c==7 and lit==3
end
local best
-- 4096개 조합을 검사하며 뒤집은 거울 번호가 더 적은 성공 조합으로 갱신한다.
for mask=0,4095 do
  local ids = {}
  for i=1,12 do
    if mask & (1<<(i-1)) ~= 0 then ids[#ids+1] = i end
  end
  if (not best or #ids < #best) and trace(mask) then best = ids end
end
print(best and (#best.." "..table.concat(best," ")) or "NO SOLUTION")
