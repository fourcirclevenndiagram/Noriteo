-- Lua 5.3+. Each state stores a stop, not an intermediate ice tile.
local map = table.concat({
  "#########", "#S..#..##", "###...c##", "#....a#.#", "##......#",
  "##.b.#.##", "##......#", "##.#...G#", "#########"
})
local start = map:find("S")
local gems = {a=1, b=2, c=4}
local queue, seen = {{start, 0, ""}}, {[start*8]=true}
local head = 1
while head <= #queue do
  local pos, mask, path = table.unpack(queue[head])
  head = head + 1
  if map:sub(pos,pos) == "G" and mask == 7 then
    print(#path .. " " .. path)
    return
  end
  for i,step in ipairs({1,9,-1,-9}) do
    local dest, collected = pos, mask
    while map:sub(dest+step,dest+step) ~= "#" do
      dest = dest + step
      collected = collected | (gems[map:sub(dest,dest)] or 0)
    end
    local key = dest*8 + collected
    if not seen[key] then
      seen[key] = true
      queue[#queue+1] = {dest, collected, path .. ("RDLU"):sub(i,i)}
    end
  end
end
print("NO SOLUTION")
