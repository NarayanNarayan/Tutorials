/**
 * Demonstrates NoInfer Utility Type in TypeScript 5.x
 * Verified via: npm run typecheck
 *
 * Key concepts:
 * - NoInfer<T> prevents inference from specific positions
 * - Useful for default type parameters that should not be inferred
 */

type NoInfer<T> = [T][T extends unknown ? 0 : never];

function createStore<T>(initial: T, options?: { serialize?: (value: NoInfer<T>) => string }): T {
  if (options?.serialize) {
    console.log(`  serialized: ${options.serialize(initial)}`);
  }
  return initial;
}

const num = createStore(42, {
  serialize: (v) => v.toFixed(2),
});

const str = createStore("hello", {
  serialize: (v) => v.toUpperCase(),
});

function pickDefault<T, U extends T = NoInfer<T>>(value: T, defaultValue: U): T {
  return value ?? defaultValue;
}

const result = pickDefault<string>("custom", "default");

export { createStore, pickDefault, num, str, result };
