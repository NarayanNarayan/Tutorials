/**
 * Demonstrates const Type Parameters in TypeScript 5.x
 * Verified via: npm run typecheck
 *
 * Key concepts:
 * - const modifier on generic type parameters
 * - Preserves literal/tuple types in generic functions
 */

function tuple<const T extends readonly unknown[]>(values: T): T {
  return values;
}

const t = tuple(["hello", 42, true] as const);
// t is readonly ["hello", 42, true]

function createConfig<const T extends Record<string, unknown>>(config: T): T {
  return config;
}

const cfg = createConfig({
  apiUrl: "https://api.example.com",
  retries: 3,
  methods: ["GET", "POST"] as const,
});
// cfg.methods is readonly ["GET", "POST"], not string[]

type First<T extends readonly unknown[]> = T extends readonly [infer H, ...unknown[]] ? H : never;

type F = First<typeof t>; // "hello"

export { tuple, createConfig, t, cfg };
