# TypeScript Tutorial - Complete Guide

Welcome to the comprehensive TypeScript tutorial covering fundamentals through advanced type-level programming.

## Table of Contents

### Fundamentals

1. [Basics](#01-basics) - Primitives, variables, inference, `any`/`unknown`/`never`
2. [Interfaces and Types](#02-interfaces-and-types) - Interfaces, type aliases, unions, intersections, literals
3. [Functions](#03-functions) - Function types, overloads, optional/default/rest parameters
4. [Classes](#04-classes) - Fields, constructors, inheritance, access modifiers, abstract classes
5. [Generics](#05-generics) - Generic functions, classes, constraints, defaults
6. [Enums and Tuples](#06-enums-and-tuples) - Enums, tuples, `readonly`, `as const`
7. [Type Narrowing](#07-type-narrowing) - Type guards, discriminated unions, assertion functions, branded types
8. [Utility Types](#08-utility-types) - Built-in and custom utility types

### Advanced Topics

9. [Advanced Types](#09-advanced-types) - Conditional types, mapped types, template literals, recursive types
10. [Generics Advanced](#10-generics-advanced) - Variadic tuples, `infer`, distributive conditionals, type-level patterns
11. [Modules and Declarations](#11-modules-and-declarations) - ES modules, `.d.ts`, declaration merging, module augmentation
12. [Decorators](#12-decorators) - Class, method, and property decorators
13. [Async Patterns](#13-async-patterns) - Promises, async/await, async iterators, typed error handling
14. [tsconfig and Tooling](#14-tsconfig-and-tooling) - Strict mode, path aliases, project references
15. [Modern Features](#15-modern-features) - `satisfies`, const type parameters, `NoInfer`, import attributes
16. [Idioms](#16-idioms) - Module pattern, async/await TAP

## Design Patterns

- [Design-Patterns/](../Design-Patterns/) - Runtime GoF + beyond-GoF (81 patterns)
- [docs/idioms/](docs/idioms/) - TypeScript/JavaScript idiom guides
- [docs/architecture.md](docs/architecture.md) - Type-level patterns in this tutorial vs runtime patterns in Design-Patterns

## Prerequisites

- Node.js 18 or higher
- Basic understanding of JavaScript
- A text editor or IDE (VS Code recommended)

## Setup

```bash
cd TypeScript
npm install
```

## How to Run Examples

**Runtime examples** (`.ts` files with `main()`):

```bash
npx tsx 01-basics/BasicTypes.ts
```

**Type-check all examples** (includes compile-only `.types.ts` files):

```bash
npm run typecheck
```

## File Conventions

| Extension | Purpose |
|-----------|---------|
| `.ts` | Runnable examples — run with `npx tsx <file>` |
| `.types.ts` | Compile-only type-level demos — verified via `npm run typecheck` |

## Learning Path

1. Start with **Basics** through **Classes** (01–04) for core syntax
2. Learn **Generics** and **Type Narrowing** (05–07) for reusable, safe code
3. Use **Utility Types** (08) before diving into advanced type manipulation
4. Study **Advanced Types** and **Generics Advanced** (09–10) for type-level programming
5. Explore **Modules**, **Decorators**, and **Async Patterns** (11–13) for real-world patterns
6. Configure projects with **tsconfig and Tooling** (14)
7. Adopt **Modern Features** (15) from TypeScript 5.x

## Quick Reference

### Top Types
- **`any`**: Disables type checking — avoid when possible
- **`unknown`**: Safe top type — must narrow before use
- **`never`**: Bottom type — unreachable values

### Common Utility Types
- **`Partial<T>`** — all properties optional
- **`Required<T>`** — all properties required
- **`Pick<T, K>`** — select properties
- **`Omit<T, K>`** — exclude properties
- **`Record<K, V>`** — object with keys K and values V
- **`ReturnType<F>`** — function return type

### Strict Mode Highlights
- `strictNullChecks` — null/undefined are distinct types
- `noImplicitAny` — error on untyped variables
- `strictFunctionTypes` — stricter function parameter checking

## Additional Resources

- [TypeScript Handbook](https://www.typescriptlang.org/docs/handbook/)
- [TypeScript Playground](https://www.typescriptlang.org/play)
- [DefinitelyTyped](https://github.com/DefinitelyTyped/DefinitelyTyped)

---

Happy Learning!
