/**
 * Compile-only custom utility type definitions.
 * Verified via: npm run typecheck
 */

/** Make selected properties optional */
type PartialBy<T, K extends keyof T> = Omit<T, K> & Partial<Pick<T, K>>;

/** Make selected properties required */
type RequiredBy<T, K extends keyof T> = Omit<T, K> & Required<Pick<T, K>>;

/** Extract non-nullable type */
type NonNullable<T> = T extends null | undefined ? never : T;

/** Deep readonly (one level) */
type DeepReadonly<T> = {
  readonly [K in keyof T]: T[K];
};

interface User {
  id: number;
  name: string;
  email?: string;
}

// PartialBy — only email optional (already optional, but demonstrates usage)
type UserUpdate = PartialBy<User, "name" | "email">;
const update: UserUpdate = { id: 1, email: "new@example.com" };

// RequiredBy — make email required
type UserWithEmail = RequiredBy<User, "email">;
const withEmail: UserWithEmail = { id: 1, name: "Alice", email: "alice@example.com" };

// NonNullable
type MaybeString = string | null | undefined;
type DefiniteString = NonNullable<MaybeString>;
const s: DefiniteString = "hello";

// DeepReadonly
type ReadonlyUser = DeepReadonly<User>;
const readonlyUser: ReadonlyUser = { id: 1, name: "Bob" };

export type { PartialBy, RequiredBy, NonNullable, DeepReadonly };
