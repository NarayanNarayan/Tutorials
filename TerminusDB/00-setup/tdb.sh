#!/usr/bin/env bash
# Run the TerminusDB CLI inside the tutorial container.
#
#   ./tdb.sh db list
#   ./tdb.sh doc get admin/example --type Film
#   ./tdb.sh --help
#
# The binary lives at /app/terminusdb/terminusdb and is NOT on $PATH inside
# the image, which is why this wrapper exists.

set -euo pipefail

CONTAINER="${TERMINUSDB_CONTAINER:-terminusdb-tutorial}"

if ! docker ps --format '{{.Names}}' | grep -qx "$CONTAINER"; then
  echo "Container '$CONTAINER' is not running. Start it with: docker compose up -d" >&2
  exit 1
fi

# MSYS_NO_PATHCONV stops Git Bash on Windows rewriting /app/... into a
# Windows path before docker sees it.
MSYS_NO_PATHCONV=1 exec docker exec -i "$CONTAINER" /app/terminusdb/terminusdb "$@"
