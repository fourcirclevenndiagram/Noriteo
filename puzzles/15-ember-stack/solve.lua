-- Ember Stack: 반복적 깊이 제한 탐색으로 가장 짧은 접두 뒤집기 경로를 찾는다.
-- Lua의 배열 인덱스는 1부터 시작하며 nil은 실패를 뜻한다.
-- Reverse and negate a prefix. Its internal adjacencies stay good or bad.
local start = {-2,3,-5,6,4,-1}
-- remaining은 남은 연산 횟수, previous는 직전 뒤집기 길이, path는 연산 기록이다.
local function search(stack, remaining, previous, path)
  -- 이웃 블록이 1씩 증가하지 않는 경계를 센다. 마지막에는 가상의 7을 붙여 끝 경계도 검사한다.
  local breaks = 0
  for i=1,6 do
    if (stack[i+1] or 7) ~= stack[i]+1 then breaks = breaks+1 end
  end
  -- 모든 경계가 이어지면 정렬 성공이다. 한 뒤집기로 경계를 최대 하나만 고칠 수 있어 남은 횟수와 비교한다.
  if breaks == 0 then return path end
  if breaks > remaining then return nil end
  for k=2,6 do
    -- 같은 접두를 두 번 연속 뒤집으면 원상 복구되므로 최단 경로에는 필요 없다.
    if previous ~= k then
      local nextStack = {}
      for i=1,6 do
        -- and/or 표현식으로 접두 구간만 역순·부호 반전해 새 상태를 만든다.
        nextStack[i] = i<=k and -stack[k+1-i] or stack[i]
      end
      local result = search(nextStack, remaining-1, k, path..k)
      if result then return result end
    end
  end
end
-- 0회부터 제한을 늘리므로 처음 성공한 결과가 최소 횟수다.
local limit = 0
while true do
  local result = search(start,limit,0,"")
  if result then print(#result.." "..result); break end
  limit = limit+1
end
