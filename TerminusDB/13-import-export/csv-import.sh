#!/usr/bin/env bash
# Import ../00-setup/data/extra-people.csv as Person documents, using WOQL `Get`.
#
#   ./csv-import.sh
#
# This is the exact recipe from README section 2, which is fiddly enough to be
# worth having as a working script. It adds 3 people to admin/example; re-run
# ./undo-csv-import.sh to remove them again.

set -euo pipefail

HOST="${TERMINUSDB_HOST:-http://localhost:6363}"
AUTH="${TERMINUSDB_AUTH:-admin:root}"
DB="${TERMINUSDB_DB:-admin/example}"

# Work from the script's own directory and use RELATIVE paths in curl -F.
# On Windows, Git Bash expands an absolute path to /c/Users/... which the
# native curl.exe cannot open, and the upload silently produces an empty body.
cd "$(dirname "${BASH_SOURCE[0]}")"
HERE="."
CSV="../00-setup/data/extra-people.csv"

# The query. Note:
#   - source is `post`, whose value must equal the multipart field name below
#   - NO `options` key: the server wants a list there, and `format` already says csv
#   - commit_info goes in the payload; query-string author/message are ignored
cat > "$HERE/.csv-query.json" <<'JSON'
{
  "query": {
    "@type": "And",
    "and": [
      {
        "@type": "Get",
        "columns": [
          { "@type": "Column", "indicator": { "@type": "Indicator", "name": "name" },      "variable": "Name" },
          { "@type": "Column", "indicator": { "@type": "Indicator", "name": "birthDate" }, "variable": "Born" }
        ],
        "resource": {
          "@type": "QueryResource",
          "source": { "@type": "Source", "post": "extra-people.csv" },
          "format": "csv"
        }
      },
      {
        "@type": "InsertDocument",
        "document": {
          "@type": "Value",
          "dictionary": {
            "@type": "DictionaryTemplate",
            "data": [
              { "@type": "FieldValuePair", "field": "@type",
                "value": { "@type": "Value", "data": { "@type": "xsd:string", "@value": "Person" } } },
              { "@type": "FieldValuePair", "field": "name",
                "value": { "@type": "Value", "variable": "Name" } }
            ]
          }
        }
      }
    ]
  },
  "commit_info": { "author": "import", "message": "csv load" }
}
JSON

echo "Importing $CSV ..."

# -F "payload=@file"  — the @ form. Using "<" makes curl drop the multipart
# content type and the server replies "Missing 'Content-Type' header".
curl -s -u "$AUTH" -X POST "$HOST/api/woql/$DB" \
  -F "payload=@$HERE/.csv-query.json;type=application/json" \
  -F "extra-people.csv=@$CSV;type=text/csv" \
  | python -c "
import sys, json
r = json.load(sys.stdin)
if r.get('api:status') == 'api:success':
    print('imported', len(r.get('bindings', [])), 'rows')
else:
    print('FAILED:', json.dumps(r)[:300])
"

rm -f "$HERE/.csv-query.json"

echo
echo "People now in $DB:"
curl -s -u "$AUTH" "$HOST/api/document/$DB?type=Person&as_list=true&unfold=false" \
  | python -c "import sys, json; d = json.load(sys.stdin); print(len(d), sorted(p['name'] for p in d))"
