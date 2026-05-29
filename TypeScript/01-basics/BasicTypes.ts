/**
 * Demonstrates Basic Types in TypeScript
 *
 * Key concepts:
 * - Primitive types: string, number, boolean, null, undefined
 * - Arrays and tuples (intro)
 * - Object types with inline annotations
 */

function demonstratePrimitives(): void {
  console.log("--- Primitive Types ---");

  const name: string = "Alice";
  const age: number = 30;
  const isActive: boolean = true;
  const nothing: null = null;
  const notDefined: undefined = undefined;

  console.log(`name: ${name}, age: ${age}, isActive: ${isActive}`);
  console.log(`null: ${nothing}, undefined: ${notDefined}`);
  console.log();
}

function demonstrateArrays(): void {
  console.log("--- Arrays ---");

  const numbers: number[] = [1, 2, 3, 4, 5];
  const names: Array<string> = ["Alice", "Bob", "Charlie"];
  const mixed: (string | number)[] = ["one", 2, "three"];

  console.log("numbers:", numbers.join(", "));
  console.log("names:", names.join(", "));
  console.log("mixed:", mixed.join(", "));
  console.log();
}

function demonstrateObjects(): void {
  console.log("--- Object Types ---");

  const user: { name: string; age: number; email?: string } = {
    name: "Bob",
    age: 25,
  };

  user.email = "bob@example.com";

  console.log("user:", JSON.stringify(user));
  console.log();
}

function main(): void {
  console.log("=== Basic Types ===\n");
  demonstratePrimitives();
  demonstrateArrays();
  demonstrateObjects();
}

main();
