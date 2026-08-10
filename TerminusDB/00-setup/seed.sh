#!/usr/bin/env bash
# Create (or recreate) the `admin/example` database and load the tutorial dataset.
#
#   ./seed.sh          create if missing, then load
#   ./seed.sh --force  delete the database first, then recreate and load
#
# Safe to re-run. Every other section of the tutorial assumes this has been run.

set -euo pipefail

HOST="${TERMINUSDB_HOST:-http://localhost:6363}"
AUTH="${TERMINUSDB_AUTH:-admin:root}"
DB="${TERMINUSDB_DB:-admin/example}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ "${1:-}" == "--force" ]]; then
  echo "Deleting $DB (if it exists) ..."
  curl -s -u "$AUTH" -X DELETE "$HOST/api/db/$DB" >/dev/null || true
fi

echo "Creating $DB ..."
curl -s -u "$AUTH" -X POST "$HOST/api/db/$DB" \
  -H 'Content-Type: application/json' \
  -d '{"label":"Film Example","comment":"TerminusDB tutorial dataset","schema":true}' \
  | grep -q 'api:success' \
  && echo "  created" \
  || echo "  already exists (continuing)"

echo "Loading schema ..."
curl -s -u "$AUTH" -X POST \
  "$HOST/api/document/$DB?graph_type=schema&author=tutorial&message=load%20schema&full_replace=true" \
  -H 'Content-Type: application/json' \
  --data-binary "@$HERE/dataset/schema.json"
echo

echo "Loading data ..."
curl -s -u "$AUTH" -X POST \
  "$HOST/api/document/$DB?author=tutorial&message=load%20data" \
  -H 'Content-Type: application/json' \
  --data-binary "@$HERE/dataset/data.json" \
  | head -c 200
echo

echo
echo "Done. Try:"
echo "  curl -u $AUTH \"$HOST/api/document/$DB?type=Film&as_list=true&unfold=false\""
