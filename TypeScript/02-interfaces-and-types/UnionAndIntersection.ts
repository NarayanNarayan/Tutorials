/**
 * Demonstrates Union and Intersection Types
 *
 * Key concepts:
 * - Union types (A | B) — value is one of several types
 * - Intersection types (A & B) — value has all properties of both
 * - Narrowing unions with type guards
 */

type StringOrNumber = string | number;

interface Named {
  name: string;
}

interface Aged {
  age: number;
}

type Person = Named & Aged;

function formatValue(value: StringOrNumber): string {
  if (typeof value === "string") {
    return value.toUpperCase();
  }
  return value.toFixed(2);
}

function demonstrateUnion(): void {
  console.log("--- Union Types ---");

  console.log(formatValue("hello"));
  console.log(formatValue(42.567));
  console.log();
}

function demonstrateIntersection(): void {
  console.log("--- Intersection Types ---");

  const person: Person = { name: "Charlie", age: 28 };
  console.log("person:", JSON.stringify(person));
  console.log();
}

function demonstrateUnionOfObjects(): void {
  console.log("--- Union of Object Types ---");

  type Cat = { kind: "cat"; meow: () => void };
  type Dog = { kind: "dog"; bark: () => void };
  type Pet = Cat | Dog;

  const cat: Pet = { kind: "cat", meow: () => console.log("meow") };
  const dog: Pet = { kind: "dog", bark: () => console.log("woof") };

  if (cat.kind === "cat") {
    cat.meow();
  }
  if (dog.kind === "dog") {
    dog.bark();
  }
  console.log();
}

function main(): void {
  console.log("=== Union and Intersection Types ===\n");
  demonstrateUnion();
  demonstrateIntersection();
  demonstrateUnionOfObjects();
}

main();
