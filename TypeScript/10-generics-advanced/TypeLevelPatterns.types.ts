/**
 * Demonstrates Type-Level Programming Patterns
 * Verified via: npm run typecheck
 *
 * Key concepts:
 * - DeepPartial, DeepReadonly
 * - Get nested property type
 * - Function property name extraction
 */

type DeepPartial<T> = {
  [K in keyof T]?: T[K] extends object ? DeepPartial<T[K]> : T[K];
};

type DeepReadonly<T> = {
  readonly [K in keyof T]: T[K] extends object ? DeepReadonly<T[K]> : T[K];
};

type Get<T, Path extends string> =
  Path extends `${infer Key}.${infer Rest}`
    ? Key extends keyof T
      ? Get<T[Key], Rest>
      : never
    : Path extends keyof T
      ? T[Path]
      : never;

interface State {
  user: {
    profile: {
      name: string;
      settings: { theme: "light" | "dark" };
    };
  };
}

type UserName = Get<State, "user.profile.name">; // string
type Theme = Get<State, "user.profile.settings.theme">; // "light" | "dark"

type FunctionPropertyNames<T> = {
  [K in keyof T]: T[K] extends (...args: unknown[]) => unknown ? K : never;
}[keyof T];

interface Service {
  id: number;
  fetch(): Promise<void>;
  save(data: unknown): void;
  name: string;
}

type ServiceMethods = FunctionPropertyNames<Service>; // "fetch" | "save"

export type { DeepPartial, DeepReadonly, Get, FunctionPropertyNames };
