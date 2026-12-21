-- Reverse and negate a prefix. Its internal adjacencies stay good or bad.
local start = {-2,3,-5,6,4,-1}
local function search(stack, remaining, previous, path)
  local breaks = 0
  for i=1,6 do
    if (stack[i+1] or 7) ~= stack[i]+1 then breaks = breaks+1 end
  end
  if breaks == 0 then return path end
  if breaks > remaining then return nil end
  for k=2,6 do
    if previous ~= k then
      local nextStack = {}
      for i=1,6 do
        nextStack[i] = i<=k and -stack[k+1-i] or stack[i]
      end
      local result = search(nextStack, remaining-1, k, path..k)
      if result then return result end
    end
  end
end
local limit = 0
while true do
  local result = search(start,limit,0,"")
  if result then print(#result.." "..result); break end
  limit = limit+1
end
