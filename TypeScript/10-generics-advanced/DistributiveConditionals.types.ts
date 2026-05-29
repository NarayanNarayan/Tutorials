/**
 * Demonstrates Distributive Conditional Types
 * Verified via: npm run typecheck
 *
 * Key concepts:
 * - Naked type parameter distributes over unions
 * - Preventing distribution with [T] wrapper
 * - Practical union filtering and transformation
 */

type ToArray<T> = T extends unknown ? T[] : never;

// Distributes: string[] | number[]
type A = ToArray<string | number>;

type ToArrayNonDist<T> = [T] extends [unknown] ? T[] : never;

// Does NOT distribute: (string | number)[]
type B = ToArrayNonDist<string | number>;

type IsNever<T> = [T] extends [never] ? true : false;

type N1 = IsNever<never>; // true
type N2 = IsNever<string>; // false

// Filter union members
type FilterStrings<T> = T extends string ? T : never;
type Strings = FilterStrings<"a" | 1 | "b" | 2>; // "a" | "b"

// Map over union
type UppercaseStrings<T> = T extends string ? Uppercase<T> : T;
type Upper = UppercaseStrings<"hello" | "world" | 42>; // "HELLO" | "WORLD" | 42

export type { ToArray, ToArrayNonDist, IsNever, FilterStrings, UppercaseStrings };
