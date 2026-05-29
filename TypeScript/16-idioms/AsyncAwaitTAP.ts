/*
 * TypeScript Idiom: Async/Await (TAP)
 * Task-based asynchronous pattern using Promises.
 */

type User = { id: string; name: string };

async function fetchUser(id: string): Promise<User> {
  await new Promise((resolve) => setTimeout(resolve, 50));
  if (id === "404") throw new Error("User not found");
  return { id, name: "Ada Lovelace" };
}

async function main(): Promise<void> {
  console.log("=== Async/Await TAP Demo ===");
  try {
    const user = await fetchUser("1");
    console.log("Loaded:", user);
    await fetchUser("404");
  } catch (err) {
    console.log("Error:", (err as Error).message);
  }
  console.log("=== Done ===");
}

main();
