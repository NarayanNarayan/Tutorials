#!/usr/bin/env bash
# Usage: ./scripts/run-cs.sh path/to/Pattern.cs
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
FILE="${1:?Usage: run-cs.sh path/to/Pattern.cs}"
cd "$ROOT"
dotnet run --project DesignPatterns.csproj -p:PatternFile="$FILE"
