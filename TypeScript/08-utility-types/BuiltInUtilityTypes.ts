/**
 * Demonstrates Built-in Utility Types in TypeScript
 *
 * Key concepts:
 * - Partial<T>, Required<T>
 * - Pick<T, K>, Omit<T, K>
 * - Record<K, V>, ReturnType<F>
 * - Readonly<T>, Exclude<T, U>, Extract<T, U>
 */

interface User {
  id: number;
  name: string;
  email: string;
  age?: number;
}

function fetchUser(): User {
  return { id: 1, name: "Alice", email: "alice@example.com", age: 30 };
}

function demonstratePartialRequired(): void {
  console.log("--- Partial and Required ---");

  type PartialUser = Partial<User>;
  type RequiredUser = Required<User>;

  const update: PartialUser = { name: "Bob" };
  const full: RequiredUser = { id: 2, name: "Bob", email: "bob@example.com", age: 25 };

  console.log("partial update:", JSON.stringify(update));
  console.log("required user:", JSON.stringify(full));
  console.log();
}

function demonstratePickOmit(): void {
  console.log("--- Pick and Omit ---");

  type UserPreview = Pick<User, "id" | "name">;
  type UserWithoutEmail = Omit<User, "email">;

  const preview: UserPreview = { id: 1, name: "Alice" };
  const noEmail: UserWithoutEmail = { id: 2, name: "Charlie", age: 28 };

  console.log("preview:", JSON.stringify(preview));
  console.log("without email:", JSON.stringify(noEmail));
  console.log();
}

function demonstrateRecordReturnType(): void {
  console.log("--- Record and ReturnType ---");

  type RolePermissions = Record<"admin" | "user" | "guest", string[]>;

  const permissions: RolePermissions = {
    admin: ["read", "write", "delete"],
    user: ["read", "write"],
    guest: ["read"],
  };

  type FetchedUser = ReturnType<typeof fetchUser>;

  const user: FetchedUser = fetchUser();
  console.log("permissions.admin:", permissions.admin.join(", "));
  console.log("fetched user:", JSON.stringify(user));
  console.log();
}

function main(): void {
  console.log("=== Built-in Utility Types ===\n");
  demonstratePartialRequired();
  demonstratePickOmit();
  demonstrateRecordReturnType();
}

main();
