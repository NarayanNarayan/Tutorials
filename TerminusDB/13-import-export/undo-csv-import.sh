#!/usr/bin/env bash
# Remove the three people added by ./csv-import.sh, restoring the tutorial
# dataset to its canonical 6 people.

set -euo pipefail

HOST="${TERMINUSDB_HOST:-http://localhost:6363}"
AUTH="${TERMINUSDB_AUTH:-admin:root}"
DB="${TERMINUSDB_DB:-admin/example}"

curl -s -u "$AUTH" "$HOST/api/document/$DB?type=Person&as_list=true&unfold=false" \
  | python -c "
import sys, json
new = {'Grace Nolan', 'Hugh Barrett', 'Iris Kavanagh'}
ids = [p['@id'] for p in json.load(sys.stdin) if p.get('name') in new]
print(json.dumps(ids))
" > /tmp/tdb-csv-ids.json

curl -s -u "$AUTH" -X DELETE \
  "$HOST/api/document/$DB?author=cleanup&message=undo%20csv%20import" \
  -H 'Content-Type: application/json' \
  --data-binary @/tmp/tdb-csv-ids.json > /dev/null

rm -f /tmp/tdb-csv-ids.json

echo "People now in $DB:"
curl -s -u "$AUTH" "$HOST/api/document/$DB?type=Person&as_list=true&unfold=false" \
  | python -c "import sys, json; d = json.load(sys.stdin); print(len(d), sorted(p['name'] for p in d))"
