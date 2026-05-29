/**
 * Demonstrates Mapped Types in TypeScript
 * Verified via: npm run typecheck
 *
 * Key concepts:
 * - [K in keyof T] syntax
 * - Modifiers: readonly, optional (?)
 * - Key remapping via as clause
 */

interface User {
  id: number;
  name: string;
  email: string;
}

type ReadonlyUser = {
  readonly [K in keyof User]: User[K];
};

type OptionalUser = {
  [K in keyof User]?: User[K];
};

type NullableUser = {
  [K in keyof User]: User[K] | null;
};

// Key remapping with as
type Getters<T> = {
  [K in keyof T as `get${Capitalize<string & K>}`]: () => T[K];
};

type UserGetters = Getters<User>;
// { getId: () => number; getName: () => string; getEmail: () => string }

// Remove readonly modifier
type Mutable<T> = {
  -readonly [K in keyof T]: T[K];
};

// Remove optional modifier
type RequiredKeys<T> = {
  [K in keyof T]-?: T[K];
};

export type { ReadonlyUser, OptionalUser, Getters, Mutable, RequiredKeys };
