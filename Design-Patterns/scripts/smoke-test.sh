#!/usr/bin/env bash
# Smoke-test all design pattern examples for available runtimes.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

PASS=0
FAIL=0
SKIP=0

run_test() {
  local name="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    echo "PASS  $name"
    PASS=$((PASS + 1))
  else
    echo "FAIL  $name"
    FAIL=$((FAIL + 1))
  fi
}

skip_test() {
  echo "SKIP  $1 (runtime not available)"
  SKIP=$((SKIP + 1))
}

have() { command -v "$1" >/dev/null 2>&1; }

# Auto-discover all pattern examples (GoF + beyond-GoF)
PATTERNS=()
while IFS= read -r f; do
  PATTERNS+=("${f%.java}")
done < <(find . -mindepth 3 -maxdepth 3 -name '*.java' ! -path './_experiment/*' ! -path './docs/*' | sort)

echo "=== Design Patterns Smoke Test ==="
echo "Root: $ROOT"
echo

if have python3; then
  for p in "${PATTERNS[@]}"; do
    run_test "python3 $p.py" python3 "${p}.py"
  done
else
  skip_test "python3 (all patterns)"
fi

if have node; then
  for p in "${PATTERNS[@]}"; do
    run_test "node $p.js" node "${p}.js"
  done
else
  skip_test "node (all patterns)"
fi

if have g++; then
  TMPDIR="${TMPDIR:-/tmp}/dp-smoke-$$"
  mkdir -p "$TMPDIR"
  for p in "${PATTERNS[@]}"; do
    base=$(basename "$p")
    run_test "g++ $p.cpp" bash -c "g++ -std=c++17 -o '$TMPDIR/$base' '${p}.cpp' && '$TMPDIR/$base'"
  done
  rm -rf "$TMPDIR"
else
  skip_test "g++ (all patterns)"
fi

if have npx && [[ -d node_modules ]]; then
  for p in "${PATTERNS[@]}"; do
    run_test "tsx $p.ts" npx tsx "${p}.ts"
  done
elif have npx; then
  echo "Installing npm deps for TypeScript..."
  npm install --silent
  for p in "${PATTERNS[@]}"; do
    run_test "tsx $p.ts" npx tsx "${p}.ts"
  done
else
  skip_test "npx/tsx (all patterns)"
fi

if have javac && javac -version >/dev/null 2>&1; then
  for p in "${PATTERNS[@]}"; do
    dir=$(dirname "$p")
    file=$(basename "$p")
    run_test "java $p" bash -c "cd '$dir' && javac '${file}.java' && java '$file'"
  done
else
  skip_test "javac (all patterns)"
fi

if have go; then
  for p in "${PATTERNS[@]}"; do
    run_test "go run $p.go" go run "${p}.go"
  done
else
  skip_test "go (all patterns)"
fi

if have dotnet; then
  for p in "${PATTERNS[@]}"; do
    run_test "dotnet $p.cs" dotnet run --project DesignPatterns.csproj -p:PatternFile="${p}.cs"
  done
else
  skip_test "dotnet (all patterns)"
fi

echo
echo "Results: $PASS passed, $FAIL failed, $SKIP skipped"
[[ "$FAIL" -eq 0 ]]
