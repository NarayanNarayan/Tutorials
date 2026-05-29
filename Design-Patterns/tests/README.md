# Design Patterns Tests

Run the smoke test script to verify all pattern examples for available runtimes:

```bash
./scripts/smoke-test.sh
```

Covers Python, Node.js, TypeScript (tsx), C++ (g++), and optionally Java, Go, and .NET when installed.

Auto-discovers all pattern folders under `01-creational/` through `11-posa/` (81 patterns total).

Expected: **324 passes** when Java/Go/dotnet are unavailable (81 patterns × 4 runtimes).
