#!/usr/bin/env bash
# Destroy the tutorial server and all its data, then rebuild and reseed.
# Use when you have experimented yourself into a corner.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$HERE"

echo "This deletes the volume 'terminusdb_tutorial_storage' and everything in it."
read -r -p "Continue? [y/N] " reply
[[ "$reply" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 0; }

docker compose down -v
docker compose up -d

echo -n "Waiting for the server "
for _ in $(seq 1 60); do
  if curl -sf -o /dev/null "http://localhost:6363/api/ok"; then
    echo " ready."
    break
  fi
  echo -n "."
  sleep 1
done

./seed.sh
