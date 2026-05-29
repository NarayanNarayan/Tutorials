/**
 * Demonstrates Promises and async/await in TypeScript
 *
 * Key concepts:
 * - Promise<T> typing
 * - async function return types
 * - Promise.all, Promise.race with typed results
 */

function delay(ms: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

async function fetchUser(id: number): Promise<{ id: number; name: string }> {
  await delay(50);
  return { id, name: `User-${id}` };
}

async function fetchUsers(ids: number[]): Promise<{ id: number; name: string }[]> {
  return Promise.all(ids.map(fetchUser));
}

async function raceRequests(): Promise<string> {
  const result = await Promise.race([
    delay(100).then(() => "slow"),
    delay(10).then(() => "fast"),
  ]);
  return result;
}

async function demonstrateAsyncAwait(): Promise<void> {
  console.log("--- async/await ---");

  const user = await fetchUser(1);
  console.log("  user:", JSON.stringify(user));
  console.log();
}

async function demonstratePromiseAll(): Promise<void> {
  console.log("--- Promise.all ---");

  const users = await fetchUsers([1, 2, 3]);
  console.log("  users:", users.map((u) => u.name).join(", "));
  console.log();
}

async function demonstratePromiseRace(): Promise<void> {
  console.log("--- Promise.race ---");

  const winner = await raceRequests();
  console.log(`  winner: ${winner}`);
  console.log();
}

async function main(): Promise<void> {
  console.log("=== Promises and async/await ===\n");
  await demonstrateAsyncAwait();
  await demonstratePromiseAll();
  await demonstratePromiseRace();
}

main();
