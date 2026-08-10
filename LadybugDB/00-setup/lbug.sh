#!/usr/bin/env bash
# Open the LadybugDB Cypher shell against the tutorial database.
#
#   ./lbug.sh                        interactive shell
#   ./lbug.sh -r                     read-only
#   echo "MATCH (n) RETURN n;" | ./lbug.sh -b -s     pipe a query in
#   ./lbug.sh < script.cypher        run a script
#
# Any extra arguments are passed straight through to `lbug`.
#
# Useful flags:
#   -b  no progress bar   -s  no query stats   -r  read-only
#   -m  output mode (box, csv, json, ...)

set -euo pipefail

CONTAINER="${LADYBUG_CONTAINER:-ladybugdb-tutorial}"
DB="${LADYBUG_DB:-/data/tutorial.lbdb}"

if ! docker ps --format '{{.Names}}' | grep -qx "$CONTAINER"; then
  echo "Container '$CONTAINER' is not running. Start it with: docker compose up -d" >&2
  exit 1
fi

# -t only when stdin is a terminal, so piping and redirection still work.
if [ -t 0 ]; then
  TTY_FLAGS="-it"
else
  TTY_FLAGS="-i"
fi

# MSYS_NO_PATHCONV stops Git Bash on Windows rewriting /data/... into a
# Windows path before docker sees it.
MSYS_NO_PATHCONV=1 exec docker exec $TTY_FLAGS "$CONTAINER" lbug "$DB" "$@"
