/**
 * Demonstrates Custom Utility Types at Runtime
 *
 * Key concepts:
 * - Partial<Omit<T, K>> for patch/update patterns
 * - See CustomUtilityTypes.types.ts for PartialBy, RequiredBy, etc.
 */

interface Product {
  id: string;
  name: string;
  price: number;
  description: string;
}

function patchProduct(id: string, updates: Partial<Omit<Product, "id">>): Product {
  const base: Product = {
    id,
    name: "Default Product",
    price: 0,
    description: "",
  };
  return { ...base, ...updates, id };
}

function demonstratePartialPatch(): void {
  console.log("--- Partial Patch Pattern ---");

  const updated = patchProduct("p-1", { name: "TypeScript Guide", price: 29.99 });
  console.log("updated:", JSON.stringify(updated));
  console.log();
}

function main(): void {
  console.log("=== Custom Utility Types ===\n");
  demonstratePartialPatch();
}

main();
