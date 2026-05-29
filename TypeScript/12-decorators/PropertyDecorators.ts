/**
 * Demonstrates Property Decorators in TypeScript
 *
 * Key concepts:
 * - Property decorator factory
 * - Tracking property metadata
 * - Format/transform on access patterns
 */

function format(formatFn: (value: string) => string) {
  return function (target: object, propertyKey: string): void {
    let value: string;

    Object.defineProperty(target, propertyKey, {
      get() {
        return value;
      },
      set(newValue: string) {
        value = formatFn(newValue);
      },
      enumerable: true,
      configurable: true,
    });
  };
}

function defaultValue(defaultVal: unknown) {
  return function (target: object, propertyKey: string): void {
    (target as Record<string, unknown>)[`_default_${propertyKey}`] = defaultVal;
  };
}

class Product {
  @format((v) => v.trim().toUpperCase())
  name!: string;

  @defaultValue(0)
  quantity!: number;

  constructor(name: string, quantity: number) {
    this.name = name;
    this.quantity = quantity;
  }

  describe(): string {
    return `${this.name} (qty: ${this.quantity})`;
  }
}

function demonstratePropertyDecorators(): void {
  console.log("--- Property Decorators ---");

  const product = new Product("  typescript guide  ", 10);
  console.log(`  describe: ${product.describe()}`);

  product.name = "  advanced patterns  ";
  console.log(`  after rename: ${product.describe()}`);
  console.log();
}

function main(): void {
  console.log("=== Property Decorators ===\n");
  demonstratePropertyDecorators();
}

main();
