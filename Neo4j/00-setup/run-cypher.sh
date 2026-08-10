#!/usr/bin/env bash
# Run a .cypher file against the tutorial container.
#
#   ./run-cypher.sh ../01-basics/NodesAndLabels.cypher
#   ./run-cypher.sh ../14-administration/UsersAndRoles.cypher system
#
# The optional second argument is the target database (default: neo4j).
# Administration commands must target `system`.

set -euo pipefail

FILE="${1:-}"
DATABASE="${2:-neo4j}"
CONTAINER="${NEO4J_CONTAINER:-neo4j-tutorial}"
USER="${NEO4J_USER:-neo4j}"
PASSWORD="${NEO4J_PASSWORD:-tutorialpass}"

if [[ -z "$FILE" ]]; then
  echo "usage: $0 <file.cypher> [database]" >&2
  exit 1
fi

if [[ ! -f "$FILE" ]]; then
  echo "no such file: $FILE" >&2
  exit 1
fi

if ! docker ps --format '{{.Names}}' | grep -qx "$CONTAINER"; then
  echo "container '$CONTAINER' is not running - try: docker compose up -d" >&2
  exit 1
fi

echo "==> $FILE (database: $DATABASE)"
docker exec -i "$CONTAINER" \
  cypher-shell -u "$USER" -p "$PASSWORD" -d "$DATABASE" --format verbose \
  < "$FILE"
