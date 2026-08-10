#!/usr/bin/env bash
# Open the Joern shell inside the tutorial container.
#
#   ./joern.sh                       interactive shell
#   ./joern.sh --script /scripts/x.sc   run a script and exit
#   echo 'cpg.method.name.l' | ./joern.sh    pipe a query in
#
# Extra arguments are passed through to `joern`.

set -euo pipefail

CONTAINER="${JOERN_CONTAINER:-joern-tutorial}"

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

# MSYS_NO_PATHCONV stops Git Bash on Windows rewriting /sample and /scripts
# into Windows paths before docker sees them.
MSYS_NO_PATHCONV=1 exec docker exec $TTY_FLAGS "$CONTAINER" joern "$@"
