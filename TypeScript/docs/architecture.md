# TypeScript Tutorial Architecture

## Overview

This tutorial mirrors the structure of the Java and PostgreSQL tutorials in this repository: numbered topic folders, README per section, and runnable example files.

## Folder Map

| Folder | Responsibility |
|--------|----------------|
| `01-basics/` … `08-utility-types/` | Fundamentals — runtime `.ts` examples |
| `09-advanced-types/` … `15-modern-features/` | Advanced topics — mix of `.ts` and `.types.ts` |
| `docs/` | Architecture and design documentation |
| `tests/` | Smoke tests (typecheck verification) |
| `_debug/` | Debugging utilities (not injected into tutorials) |
| `_experiment/` | Sample data and experimental code |
| `generated/` | Generated output files |

## File Conventions

### Runtime files (`.ts`)

- JSDoc header explaining concepts
- `main()` function with labeled console output sections
- Invoked at bottom: `main();`
- Run with: `npx tsx path/to/file.ts`

### Type-level files (`.types.ts`)

- Demonstrate compile-time type behavior
- Use type aliases and `@ts-expect-error` for negative examples
- Verified with: `npm run typecheck`
- Not intended for direct execution

## tsconfig Layout

- Root `tsconfig.json` — strict mode, NodeNext modules, experimental decorators
- `14-tsconfig-and-tooling/` — example configs for paths, project references, strict flags

## Design Patterns Used (Type-Level)

These are **compile-time** TypeScript patterns in this tutorial:

| Pattern | Where |
|---------|-------|
| Discriminated unions | `07-type-narrowing/DiscriminatedUnions.ts` |
| Branded/nominal types | `07-type-narrowing/BrandedTypes.ts` |
| Type-level utilities | `08-utility-types/`, `09-advanced-types/`, `10-generics-advanced/` |
| Module augmentation | `11-modules-and-declarations/ModuleAugmentation.types.ts` |
| Decorator metadata | `12-decorators/` |

**Runtime GoF patterns** (Singleton, Observer, Strategy, etc.) with TypeScript implementations are in the cross-language [`Design-Patterns/`](../../Design-Patterns/) track — see [`Design-Patterns/docs/real-world-usage.md`](../../Design-Patterns/docs/real-world-usage.md).

## External APIs

| Tool | Usage |
|------|-------|
| `typescript` | Type checking (`tsc --noEmit`) |
| `tsx` | Run `.ts` examples without pre-compilation |

Example:

```bash
cd TypeScript
npm install
npm run typecheck
npx tsx 01-basics/BasicTypes.ts
```
