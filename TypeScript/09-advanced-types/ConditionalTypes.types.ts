/**
 * Demonstrates Conditional Types in TypeScript
 * Verified via: npm run typecheck
 *
 * Key concepts:
 * - T extends U ? X : Y
 * - Distributive behavior over naked type parameters
 * - Filtering types with conditionals
 */

type IsString<T> = T extends string ? true : false;

type A = IsString<string>; // true
type B = IsString<number>; // false

// Distributive: IsString<string | number> => true | false
type C = IsString<string | number>;

type NonNullable<T> = T extends null | undefined ? never : T;
type D = NonNullable<string | null | undefined>; // string

type Flatten<T> = T extends Array<infer U> ? U : T;
type E = Flatten<string[]>; // string
type F = Flatten<number>; // number

// Filter out types from union
type Exclude<T, U> = T extends U ? never : T;
type G = Exclude<"a" | "b" | "c", "a">; // "b" | "c"

type Extract<T, U> = T extends U ? T : never;
type H = Extract<"a" | "b" | "c", "a" | "c">; // "a" | "c"

export type { IsString, Flatten, NonNullable };
