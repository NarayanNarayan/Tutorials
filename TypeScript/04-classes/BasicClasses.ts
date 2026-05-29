/**
 * Demonstrates Basic Classes in TypeScript
 *
 * Key concepts:
 * - Class fields and methods
 * - Constructor parameter properties
 * - Getter and setter
 */

class Product {
  constructor(
    public readonly id: string,
    public name: string,
    private _price: number,
  ) {}

  get price(): number {
    return this._price;
  }

  set price(value: number) {
    if (value < 0) throw new Error("Price cannot be negative");
    this._price = value;
  }

  describe(): string {
    return `${this.name} ($${this.price.toFixed(2)})`;
  }
}

function demonstrateBasicClass(): void {
  console.log("--- Basic Class ---");

  const product = new Product("p1", "TypeScript Book", 29.99);
  console.log(product.describe());
  product.price = 24.99;
  console.log("After discount:", product.describe());
  console.log();
}

function demonstrateParameterProperties(): void {
  console.log("--- Constructor Parameter Properties ---");

  class Point {
    constructor(
      public x: number,
      public y: number,
    ) {}

    distanceFromOrigin(): number {
      return Math.sqrt(this.x ** 2 + this.y ** 2);
    }
  }

  const p = new Point(3, 4);
  console.log(`Point(${p.x}, ${p.y}) distance: ${p.distanceFromOrigin()}`);
  console.log();
}

function main(): void {
  console.log("=== Basic Classes ===\n");
  demonstrateBasicClass();
  demonstrateParameterProperties();
}

main();
