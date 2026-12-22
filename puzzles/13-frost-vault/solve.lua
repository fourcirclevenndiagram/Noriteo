-- Lua 5.3+. Each state stores a stop, not an intermediate ice tile.
-- 얼음 금고: 벽까지 연속 이동하는 규칙에서 보석 세 개를 모두 모아 G에 정지하는 최소 방향 선택 횟수를 BFS로 찾는다.
local map = table.concat({
  "#########", "#S..#..##", "###...c##", "#....a#.#", "##......#",
  "##.b.#.##", "##......#", "##.#...G#", "#########"
})
-- Lua 문자열 인덱스는 1부터 시작한다. gems 테이블은 a,b,c를 서로 다른 비트값으로 대응시킨다.
local start = map:find("S")
local gems = {a=1, b=2, c=4}
-- 상태는 (위치, 보석 마스크, 경로) 튜플을 테이블로 표현한다. 위치×8+마스크는 방문 키이다.
local queue, seen = {{start, 0, ""}}, {[start*8]=true}
local head = 1
-- head를 증가시켜 큐 앞에서부터 상태를 확인한다. table.remove(1)로 전체를 이동시키지 않아도 된다.
while head <= #queue do
  local pos, mask, path = table.unpack(queue[head])
  head = head + 1
  -- G에 멈춘 상태이고 세 비트가 모두 1인 경우만 최단 해로 인정한다.
  if map:sub(pos,pos) == "G" and mask == 7 then
    print(#path .. " " .. path)
    return
  end
  for i,step in ipairs({1,9,-1,-9}) do
    local dest, collected = pos, mask
    -- 방향 증분만큼 벽 직전까지 이동한다. |는 비트 OR 연산으로 이미 획득한 보석을 유지하며 새 비트를 설정한다.
    while map:sub(dest+step,dest+step) ~= "#" do
      dest = dest + step
      collected = collected | (gems[map:sub(dest,dest)] or 0)
    end
    -- 정지 위치와 보석 조합을 유일한 숫자로 표현한다. 처음 본 상태만 큐 끝에 추가하여 반복을 방지한다.
    local key = dest*8 + collected
    if not seen[key] then
      seen[key] = true
      queue[#queue+1] = {dest, collected, path .. ("RDLU"):sub(i,i)}
    end
  end
end
print("NO SOLUTION")
