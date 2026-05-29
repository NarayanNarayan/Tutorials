# Async/Await (TAP)

Task-based asynchronous pattern using Promises and `async`/`await`.

## Problem

Callback pyramids and difficult error handling for async I/O.

## Solution

```typescript
async function fetchUser(id: string): Promise<User> {
  const res = await fetch(`/api/users/${id}`);
  if (!res.ok) throw new Error(`HTTP ${res.status}`);
  return res.json() as Promise<User>;
}
```

## In the Wild

- **Promise**: ES2015 async primitive
- **async/await**: syntactic sugar over Promises
- **FuturePromise pattern**: [Design-Patterns/06-concurrency/FuturePromise/](../../Design-Patterns/06-concurrency/FuturePromise/)

See: [`../../16-idioms/AsyncAwaitTAP.ts`](../../16-idioms/AsyncAwaitTAP.ts), [`../13-async-patterns/`](../13-async-patterns/)
