#!/usr/bin/env bash
# Send one named operation from queries.graphql to the server.
#
#   ./run.sh basicFilm
#   ./run.sh counts
#   ./run.sh                 # list the available operation names
#
# Works by sending the whole document plus an operationName, which is exactly
# what a GraphQL client does.

set -euo pipefail

HOST="${TERMINUSDB_HOST:-http://localhost:6363}"
AUTH="${TERMINUSDB_AUTH:-admin:root}"
DB="${TERMINUSDB_DB:-admin/example}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FILE="$HERE/queries.graphql"

if [[ $# -eq 0 ]]; then
  echo "Operations in queries.graphql:"
  grep -E '^(query|mutation) ' "$FILE" | awk '{print "  " $2}'
  exit 0
fi

# Build the JSON body with python so the GraphQL document is escaped correctly.
python -c "
import json, sys
doc = open(sys.argv[1], encoding='utf-8').read()
print(json.dumps({'query': doc, 'operationName': sys.argv[2]}))
" "$FILE" "$1" > /tmp/tdb-gql-body.json

curl -s -u "$AUTH" -X POST "$HOST/api/graphql/$DB" \
  -H 'Content-Type: application/json' \
  --data-binary @/tmp/tdb-gql-body.json
echo
