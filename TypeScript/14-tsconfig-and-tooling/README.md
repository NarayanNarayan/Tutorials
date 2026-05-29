# tsconfig and Tooling

Strict mode options, path aliases, project references, and compiler configuration patterns.

## Files

- `StrictMode.ts` — Examples affected by strict compiler flags
- `tsconfig.strict.json` — Maximum strictness example
- `tsconfig.paths.json` — Path alias configuration
- `ProjectReferences/` — Multi-project setup

## Run

```bash
npx tsx 14-tsconfig-and-tooling/StrictMode.ts
npx tsc -p 14-tsconfig-and-tooling/ProjectReferences/tsconfig.app.json --noEmit
```
