#!/usr/bin/env bash
# Create the tutorial database and load the schema and data.
#
#   ./seed.sh           create if missing, then load
#   ./seed.sh --force   delete the database first, then rebuild
#
# Every other section assumes this has been run.

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

CONTAINER="${LADYBUG_CONTAINER:-ladybugdb-tutorial}"
DB_HOST_DIR="./data"
DB_NAME="${LBUG_FILE:-tutorial.lbdb}"
DB="/data/${DB_NAME}"

if ! docker ps --format '{{.Names}}' | grep -qx "$CONTAINER"; then
  echo "Container '$CONTAINER' is not running. Start it with: docker compose up -d" >&2
  exit 1
fi

if [[ "${1:-}" == "--force" ]]; then
  echo "Removing the existing database ..."
  # Explorer holds a handle on the database directory; stop it first.
  docker compose stop explorer >/dev/null 2>&1 || true
  rm -rf "${DB_HOST_DIR:?}/${DB_NAME}" "${DB_HOST_DIR}/${DB_NAME}.wal" 2>/dev/null || true
fi

run_script() {
  MSYS_NO_PATHCONV=1 docker exec -i "$CONTAINER" \
    lbug "$DB" -b -s < "$1"
}

echo "Loading schema ..."
run_script dataset/schema.cypher | grep -iE "created|error" || true

echo "Loading data ..."
run_script dataset/data.cypher | grep -iE "error" || true

echo "Installing extensions (algo, fts, vector, json) ..."
MSYS_NO_PATHCONV=1 docker exec -i "$CONTAINER" lbug "$DB" -b -s <<'CYPHER' \
  | grep -iE "installed|error" || true
INSTALL algo;
INSTALL fts;
INSTALL vector;
INSTALL json;
CYPHER

echo
echo "Row counts:"
MSYS_NO_PATHCONV=1 docker exec -i "$CONTAINER" lbug "$DB" -b -s <<'CYPHER'
MATCH (p:Person)   RETURN 'Person'   AS node_table, count(*) AS n
UNION ALL MATCH (k:Package) RETURN 'Package' AS node_table, count(*) AS n
UNION ALL MATCH (c:Company) RETURN 'Company' AS node_table, count(*) AS n;
CYPHER

echo
echo "Done. Open the shell with:  ./lbug.sh"
echo "Explorer UI:                http://localhost:8000"
echo
echo "Note: Explorer is READ_ONLY by default so it cannot take the write lock."
echo "      See the README for why that matters."
