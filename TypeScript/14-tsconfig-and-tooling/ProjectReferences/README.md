# Project References

Demonstrates TypeScript project references for multi-package monorepos.

## Files

- `tsconfig.base.json` — Shared compiler options
- `tsconfig.app.json` — Application project referencing base

## Usage

```bash
npx tsc -p 14-tsconfig-and-tooling/ProjectReferences/tsconfig.app.json --noEmit
```

Project references enable:
- Incremental builds across packages
- Enforcing dependency boundaries
- Faster compilation in large codebases
