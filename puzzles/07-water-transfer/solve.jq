# jq is a JSON transformation language; represent the BFS state as JSON.
# [물 옮기기] JSON 배열과 객체를 사용해 BFS로 최단 이동 순서를 찾는 jq 프로그램이다. key는 수량 배열을 쉼표 구분 문자열로 바꾼다.
def key: map(tostring) | join(",");
# moves는 현재 물통 수량 $s에서 가능한 모든 다음 상태와 이동 이름을 생성하는 필터다.
def moves($s):
  [10,7,3] as $cap |
  # range 값으로 출발·도착 물통 번호를 각각 생성하고 select로 서로 같은 두 번호를 제외한다.
  range(0;3) as $i | range(0;3) as $j | select($i != $j) |
  # 출발 물통에 든 양과 도착 물통의 여유 용량 중 작은 값을 붓는다. amount가 양수인 이동만 남긴다.
  ([$s[$i], ($cap[$j]-$s[$j])] | min) as $amount |
  select($amount>0) |
  # 같은 양을 빼고 더해 전체 물의 양을 유지한 새로운 상태 s와 A~C로 표기한 이동 m을 만든다.
  {s: ($s | .[$i]-=$amount | .[$j]+=$amount),
   m: (["A","B","C"][$i]+["A","B","C"][$j])};
# bfs는 큐 q와 방문 기록 객체 seen을 입력받아 답을 찾는 재귀 필터이다.
def bfs:
  if (.q|length)==0 then "NO SOLUTION"
  else .q[0] as $cur |
    # 선입선출 큐의 맨 앞 상태가 목표라면 해당 경로를 출력한다. 첫 도달의 이동 횟수가 최솟값이다.
    if $cur.s==[5,5,0] then
      ([($cur.path|length|tostring)]+$cur.path|join(" "))
    else
      # 배열 슬라이스로 큐 앞 상태를 제거하고 reduce로 생성된 다음 상태들을 하나씩 순회한다.
      .q |= .[1:] |
      reduce moves($cur.s) as $v (.;
        # 상태 배열을 키로 바꾸어 방문 여부를 확인한 후, 새 상태라면 seen에 기록하고 경로를 확장해 큐 뒤에 추가한다.
        ($v.s|key) as $k |
        if .seen[$k] then . else
          .seen[$k]=true |
          .q += [{s:$v.s,path:($cur.path+[$v.m])}]
        end) |
      # 모든 다음 상태를 등록한 뒤 bfs를 다시 호출하여 큐의 다음 항목을 확인한다.
      bfs
    end
  end;
# 초기 상태는 10,0,0이며 이동 기록은 비어 있다. 중복 방문 방지를 위해 시작 상태를 seen에 넣는다.
{q:[{s:[10,0,0],path:[]}],seen:{"10,0,0":true}} | bfs
