#!/usr/bin/env bash
# Identical queries, identical graph (20k nodes / 100k edges), both engines.
# Each query is run twice; the second (warm) run is reported.
export MSYS_NO_PATHCONV=1

QUERIES=(
"MATCH (a:B {id:0})-[:LINK]->(b) RETURN count(DISTINCT b) AS n;|1-hop"
"MATCH (a:B {id:0})-[:LINK*1..2]->(b) RETURN count(DISTINCT b) AS n;|2-hop"
"MATCH (a:B {id:0})-[:LINK*1..3]->(b) RETURN count(DISTINCT b) AS n;|3-hop"
"MATCH (a:B {id:0})-[:LINK*1..4]->(b) RETURN count(DISTINCT b) AS n;|4-hop"
"MATCH (a:B {id:0})-[:LINK*1..5]->(b) RETURN count(DISTINCT b) AS n;|5-hop"
"MATCH (n:B) RETURN avg(n.val) AS a;|aggregate-20k"
"MATCH (a:B)-[:LINK]->(b:B) WHERE a.val = 7 RETURN count(*) AS n;|filtered-join"
)

echo "engine,query,result,ms"

for entry in "${QUERIES[@]}"; do
  q="${entry%%|*}"; label="${entry##*|}"

  # --- Neo4j: parse "ready to start consuming query after X ms, results consumed after another Y ms"
  docker exec neo4j-tutorial cypher-shell -u neo4j -p tutorialpass --format verbose "$q" > /dev/null 2>&1
  out=$(docker exec neo4j-tutorial cypher-shell -u neo4j -p tutorialpass --format verbose "$q" 2>&1)
  res=$(echo "$out" | grep -oE "^\| [0-9.]+ +\|" | head -1 | tr -dc '0-9.')
  t1=$(echo "$out" | grep -oE "after [0-9]+ ms" | head -1 | grep -oE "[0-9]+")
  t2=$(echo "$out" | grep -oE "another [0-9]+ ms" | head -1 | grep -oE "[0-9]+")
  echo "neo4j,$label,${res:-?},$(( ${t1:-0} + ${t2:-0} ))"

  # --- LadybugDB: parse "Time: X ms (compiling), Y ms (executing)"
  echo "$q" | docker exec -i ladybugdb-tutorial lbug /data/bench.lbdb -b > /dev/null 2>&1
  lout=$(echo "$q" | docker exec -i ladybugdb-tutorial lbug /data/bench.lbdb -b 2>&1 | sed 's/\x1b\[[0-9;]*[a-zA-Z]//g')
  lres=$(echo "$lout" | grep -oE "^│ [0-9.]+ +│" | head -1 | tr -dc '0-9.')
  lms=$(echo "$lout" | grep -oE "[0-9.]+ms \(executing\)" | head -1 | grep -oE "[0-9.]+")
  lcomp=$(echo "$lout" | grep -oE "[0-9.]+ms \(compiling\)" | head -1 | grep -oE "[0-9.]+")
  echo "ladybug,$label,${lres:-?},$(python -c "print(round(${lcomp:-0}+${lms:-0},2))" 2>/dev/null || echo "?")"
done
