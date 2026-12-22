-- 스카이라인: 5×5 격자에서 각 행과 열의 높이 1~5를 중복 없이 배치하며 방향별 가시 개수 단서를 맞춘다.
local left, right, top = {0,2,2,0,0}, {0,3,2,0,2}, {3,0,0,0,2}
-- grid는 격자, rows/cols는 행별/열별 사용 높이를 true 값으로 기록하는 테이블이다. 단서 0은 미지정이다.
local grid, rows, cols = {}, {}, {}
for i=1,5 do grid[i], rows[i], cols[i] = {}, {}, {} end

-- 입력된 시작 좌표 및 방향으로 5칸을 순회하고 가장 큰 높이가 갱신될 때마다 가시 건물 수를 증가시킨다.
local function visible(r,c,dr,dc)
  local high, count = 0, 0
  for _=1,5 do
    local h = grid[r][c]
    if h > high then high, count = h, count+1 end
    r,c = r+dr,c+dc
  end
  return count
end
-- pos번째 칸에 가능한 높이를 할당하는 백트래킹이다.
local function search(pos)
  -- 모든 칸의 제약이 만족되면 각 행을 숫자 문자열로 연결하여 출력한다.
  if pos == 25 then
    local out = {}
    for r=1,5 do out[r] = table.concat(grid[r]) end
    print(table.concat(out," "))
    return
  end
  -- Lua의 테이블은 1부터 시작한다. //는 정수 몫이므로 pos에서 행, %로 열을 계산하여 각각 1을 더한다.
  local r,c = pos//5+1, pos%5+1
  for h=1,5 do
    -- 현재 행과 열에서 해당 높이가 미사용인 경우에만 후보가 된다.
    if not rows[r][h] and not cols[c][h] then
      grid[r][c] = h
      -- 행/열이 완성된 시점에만 해당 가시성 단서를 검사한다. or 단락 평가로 아직 완성되지 않은 행/열을 읽지 않는다.
      if (c<5 or left[r]==0 or visible(r,1,0,1)==left[r])
        and (c<5 or right[r]==0 or visible(r,5,0,-1)==right[r])
        and (r<5 or top[c]==0 or visible(1,c,1,0)==top[c]) then
        -- 높이 사용 여부를 기록하고 다음 칸을 탐색한다. nil을 대입하여 표시를 제거함으로써 상태를 복원한다.
        rows[r][h],cols[c][h] = true,true
        search(pos+1)
        -- 재귀 호출을 마쳤으므로 현재 선택한 높이의 사용 기록을 비워 다음 가능성을 시험한다.
        rows[r][h],cols[c][h] = nil,nil
      end
    end
  end
end
search(0)
