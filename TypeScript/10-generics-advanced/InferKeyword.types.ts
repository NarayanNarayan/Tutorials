/**
 * Demonstrates the infer Keyword in TypeScript
 * Verified via: npm run typecheck
 *
 * Key concepts:
 * - infer in conditional types
 * - infer in function return/parameter positions
 * - infer with variadic tuples
 */

type ReturnType<T> = T extends (...args: unknown[]) => infer R ? R : never;

type R1 = ReturnType<() => string>; // string
type R2 = ReturnType<(x: number) => boolean>; // boolean

type Parameters<T> = T extends (...args: infer P) => unknown ? P : never;

type P1 = Parameters<(a: string, b: number) => void>; // [string, number]

type FirstArg<T> = T extends (first: infer F, ...rest: unknown[]) => unknown ? F : never;

type F = FirstArg<(name: string, age: number) => void>; // string

type UnwrapPromise<T> = T extends Promise<infer U> ? U : T;

type U1 = UnwrapPromise<Promise<string>>; // string
type U2 = UnwrapPromise<number>; // number

type ArrayElementType<T> = T extends (infer U)[] ? U : never;

type E = ArrayElementType<string[]>; // string

export type { ReturnType, Parameters, FirstArg, UnwrapPromise, ArrayElementType };
