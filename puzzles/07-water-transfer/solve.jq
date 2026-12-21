# jq is a JSON transformation language; represent the BFS state as JSON.
def key: map(tostring) | join(",");
def moves($s):
  [10,7,3] as $cap |
  range(0;3) as $i | range(0;3) as $j | select($i != $j) |
  ([$s[$i], ($cap[$j]-$s[$j])] | min) as $amount |
  select($amount>0) |
  {s: ($s | .[$i]-=$amount | .[$j]+=$amount),
   m: (["A","B","C"][$i]+["A","B","C"][$j])};
def bfs:
  if (.q|length)==0 then "NO SOLUTION"
  else .q[0] as $cur |
    if $cur.s==[5,5,0] then
      ([($cur.path|length|tostring)]+$cur.path|join(" "))
    else
      .q |= .[1:] |
      reduce moves($cur.s) as $v (.;
        ($v.s|key) as $k |
        if .seen[$k] then . else
          .seen[$k]=true |
          .q += [{s:$v.s,path:($cur.path+[$v.m])}]
        end) |
      bfs
    end
  end;
{q:[{s:[10,0,0],path:[]}],seen:{"10,0,0":true}} | bfs
