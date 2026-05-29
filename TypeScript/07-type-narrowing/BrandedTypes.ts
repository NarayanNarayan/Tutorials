/**
 * Demonstrates Branded Types in TypeScript
 *
 * Key concepts:
 * - Nominal typing via brand property
 * - Preventing accidental mixing of structurally identical types
 * - Factory functions for branded values
 */

type UserId = string & { readonly __brand: "UserId" };
type OrderId = string & { readonly __brand: "OrderId" };

function createUserId(id: string): UserId {
  return id as UserId;
}

function createOrderId(id: string): OrderId {
  return id as OrderId;
}

function getUser(userId: UserId): string {
  return `User profile for ${userId}`;
}

function getOrder(orderId: OrderId): string {
  return `Order details for ${orderId}`;
}

type Email = string & { readonly __brand: "Email" };
type Password = string & { readonly __brand: "Password" };

function createEmail(value: string): Email {
  if (!value.includes("@")) throw new Error("Invalid email");
  return value as Email;
}

function login(email: Email, password: Password): boolean {
  return email.length > 0 && password.length >= 8;
}

function demonstrateBrandedIds(): void {
  console.log("--- Branded IDs ---");

  const userId = createUserId("user-123");
  const orderId = createOrderId("order-456");

  console.log(getUser(userId));
  console.log(getOrder(orderId));

  // getUser(orderId); // Error: OrderId is not assignable to UserId
  console.log();
}

function demonstrateBrandedCredentials(): void {
  console.log("--- Branded Credentials ---");

  const email = createEmail("user@example.com");
  const password = "secret123" as Password;

  console.log(`Login success: ${login(email, password)}`);
  // login(password, email); // Error: arguments swapped — caught at compile time
  console.log();
}

function main(): void {
  console.log("=== Branded Types ===\n");
  demonstrateBrandedIds();
  demonstrateBrandedCredentials();
}

main();
