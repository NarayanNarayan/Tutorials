/**
 * Demonstrates Variadic Tuple Types in TypeScript
 * Verified via: npm run typecheck
 *
 * Key concepts:
 * - ...T spread in tuple types
 * - Concat, Prepend, Tail patterns
 * - Rest elements in function types
 */

type Concat<T extends unknown[], U extends unknown[]> = [...T, ...U];

type T1 = Concat<[1, 2], [3, 4]>; // [1, 2, 3, 4]

type Head<T extends unknown[]> = T extends [infer H, ...unknown[]] ? H : never;
type Tail<T extends unknown[]> = T extends [unknown, ...infer R] ? R : never;

type H = Head<[1, 2, 3]>; // 1
type R = Tail<[1, 2, 3]>; // [2, 3]

type Length<T extends unknown[]> = T["length"];

type Drop<N extends number, T extends unknown[], Acc extends unknown[] = []> =
  Acc["length"] extends N
    ? T
    : T extends [infer H, ...infer Rest]
      ? Drop<N, Rest, [...Acc, H]>
      : never;

type Last<T extends unknown[]> = T extends [...unknown[], infer L] ? L : never;
type L = Last<[1, 2, 3]>; // 3

export type { Concat, Head, Tail, Last };
