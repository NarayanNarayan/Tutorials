/**
 * Demonstrates Abstract Classes in TypeScript
 *
 * Key concepts:
 * - Abstract classes cannot be instantiated directly
 * - Abstract methods must be implemented by subclasses
 * - Concrete methods can be shared in the base class
 */

abstract class Shape {
  constructor(protected color: string) {}

  abstract area(): number;
  abstract perimeter(): number;

  describe(): string {
    return `${this.color} shape — area: ${this.area().toFixed(2)}, perimeter: ${this.perimeter().toFixed(2)}`;
  }
}

class Circle extends Shape {
  constructor(color: string, private radius: number) {
    super(color);
  }

  area(): number {
    return Math.PI * this.radius ** 2;
  }

  perimeter(): number {
    return 2 * Math.PI * this.radius;
  }
}

class Rectangle extends Shape {
  constructor(
    color: string,
    private width: number,
    private height: number,
  ) {
    super(color);
  }

  area(): number {
    return this.width * this.height;
  }

  perimeter(): number {
    return 2 * (this.width + this.height);
  }
}

function demonstrateAbstractClasses(): void {
  console.log("--- Abstract Classes ---");

  const shapes: Shape[] = [
    new Circle("red", 5),
    new Rectangle("blue", 4, 6),
  ];

  for (const shape of shapes) {
    console.log(shape.describe());
  }
  console.log();
}

function main(): void {
  console.log("=== Abstract Classes ===\n");
  demonstrateAbstractClasses();
}

main();
