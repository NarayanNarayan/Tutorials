# Module Pattern

Encapsulate private state with closures; expose a public API (IIFE or ES modules).

## Problem

Global namespace pollution and uncontrolled mutable state in scripts.

## Solution

```typescript
const counter = (() => {
  let count = 0;
  return {
    increment() { count += 1; return count; },
    get() { return count; },
  };
})();
```

## In the Wild

- **Node.js**: CommonJS module encapsulation
- **ES Modules**: `export` / `import` as standard module pattern
- **Revealing Module**: return object with public methods only

## Relation to GoF

**Singleton** via closure; **Facade** over internal state.

See: [`../../16-idioms/ModulePattern.ts`](../../16-idioms/ModulePattern.ts)
