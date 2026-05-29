/**
 * Demonstrates Interfaces in TypeScript
 *
 * Key concepts:
 * - Interface definitions
 * - Optional and readonly properties
 * - Extending interfaces
 * - Index signatures
 */

interface User {
  readonly id: number;
  name: string;
  email?: string;
}

interface Admin extends User {
  permissions: string[];
}

interface StringDictionary {
  [key: string]: string;
}

function createUser(name: string): User {
  return { id: Date.now(), name };
}

function demonstrateBasicInterface(): void {
  console.log("--- Basic Interface ---");

  const user = createUser("Alice");
  console.log("user:", JSON.stringify(user));
  console.log();
}

function demonstrateExtending(): void {
  console.log("--- Extending Interfaces ---");

  const admin: Admin = {
    id: 1,
    name: "Super Admin",
    email: "admin@example.com",
    permissions: ["read", "write", "delete"],
  };

  console.log("admin:", JSON.stringify(admin));
  console.log();
}

function demonstrateIndexSignature(): void {
  console.log("--- Index Signature ---");

  const translations: StringDictionary = {
    hello: "Hola",
    goodbye: "Adiós",
  };

  console.log("translations:", JSON.stringify(translations));
  console.log();
}

function main(): void {
  console.log("=== Interfaces ===\n");
  demonstrateBasicInterface();
  demonstrateExtending();
  demonstrateIndexSignature();
}

main();
