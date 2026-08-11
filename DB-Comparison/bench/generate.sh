#!/usr/bin/env bash
# Generate the synthetic graph and load it into Neo4j and LadybugDB.
# Both engines end up with provably the same 20k nodes / 100k edges.
set -euo pipefail
export MSYS_NO_PATHCONV=1

N=${N:-20000}
NEO=${NEO_CONTAINER:-neo4j-tutorial}
LBUG=${LBUG_CONTAINER:-ladybugdb-tutorial}
NEO_PASS=${NEO4J_PASSWORD:-tutorialpass}

# LadybugDB reads CSVs from whatever host directory is mounted at /data.
LBUG_DATA=$(docker inspect "$LBUG" \
  --format '{{range .Mounts}}{{if eq .Destination "/data"}}{{.Source}}{{end}}{{end}}')
echo "LadybugDB /data -> $LBUG_DATA"

echo "Generating $N nodes and $((N*5)) edges ..."
python - "$N" "$LBUG_DATA" <<'PY'
import sys, os
n = int(sys.argv[1]); out = sys.argv[2]
with open(os.path.join(out, "bench_nodes.csv"), "w") as f:
    f.write("id,val\n")
    for i in range(n):
        f.write(f"{i},{i%100}\n")
with open(os.path.join(out, "bench_edges.csv"), "w") as f:
    f.write("from,to\n")
    for i in range(n):
        for t in ((i*7+1)%n, (i*13+5)%n, (i*29+11)%n, (i*31+17)%n, (i*37+23)%n):
            f.write(f"{i},{t}\n")
print("csv written")
PY

echo "Loading Neo4j ..."
docker exec -i "$NEO" cypher-shell -u neo4j -p "$NEO_PASS" <<CYPHER
MATCH (n:B) DETACH DELETE n;
CREATE INDEX b_id IF NOT EXISTS FOR (n:B) ON (n.id);
CALL db.awaitIndexes();
UNWIND range(0, $((N-1))) AS i CREATE (:B {id: i, val: i % 100});
CALL {
  UNWIND range(0, $((N-1))) AS i
  MATCH (a:B {id: i})
  UNWIND [ (i*7+1) % $N, (i*13+5) % $N, (i*29+11) % $N,
           (i*31+17) % $N, (i*37+23) % $N ] AS t
  MATCH (b:B {id: t})
  CREATE (a)-[:LINK]->(b)
} IN TRANSACTIONS OF 2000 ROWS;
MATCH (n:B) RETURN count(n) AS neo4j_nodes;
MATCH (:B)-[r:LINK]->(:B) RETURN count(r) AS neo4j_edges;
CYPHER

echo "Loading LadybugDB ..."
docker exec -i "$LBUG" sh -c 'rm -rf /data/bench.lbdb*'
docker exec -i "$LBUG" lbug /data/bench.lbdb -b -s <<'CYPHER'
CREATE NODE TABLE B (id INT64 PRIMARY KEY, val INT64);
CREATE REL TABLE LINK (FROM B TO B);
COPY B FROM '/data/bench_nodes.csv';
COPY LINK FROM '/data/bench_edges.csv';
MATCH (n:B) RETURN count(*) AS ladybug_nodes;
MATCH ()-[r:LINK]->() RETURN count(*) AS ladybug_edges;
CYPHER

echo "Done. Now run ./bench.sh"
