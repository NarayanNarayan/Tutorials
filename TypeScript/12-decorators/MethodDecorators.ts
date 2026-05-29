/**
 * Demonstrates Method Decorators in TypeScript
 *
 * Key concepts:
 * - Method decorator factory
 * - Replacing or wrapping method descriptors
 * - Logging and validation patterns
 */

function log(_target: object, propertyKey: string, descriptor: PropertyDescriptor): PropertyDescriptor {
  const original = descriptor.value as (...args: unknown[]) => unknown;

  descriptor.value = function (...args: unknown[]) {
    console.log(`  → ${propertyKey}(${args.join(", ")})`);
    const result = original.apply(this, args);
    console.log(`  ← ${propertyKey} returned: ${result}`);
    return result;
  };

  return descriptor;
}

function validate(_target: object, _propertyKey: string, descriptor: PropertyDescriptor): PropertyDescriptor {
  const original = descriptor.value as (amount: number) => number;

  descriptor.value = function (amount: number) {
    if (amount <= 0) throw new Error("Amount must be positive");
    return original.call(this, amount);
  };

  return descriptor;
}

class Calculator {
  @log
  add(a: number, b: number): number {
    return a + b;
  }

  @validate
  @log
  multiply(a: number, b: number): number {
    return a * b;
  }
}

function demonstrateMethodDecorators(): void {
  console.log("--- Method Decorators ---");

  const calc = new Calculator();
  calc.add(3, 4);
  calc.multiply(5, 6);

  try {
    calc.multiply(-1, 5);
  } catch (e) {
    console.log(`  Error: ${(e as Error).message}`);
  }
  console.log();
}

function main(): void {
  console.log("=== Method Decorators ===\n");
  demonstrateMethodDecorators();
}

main();
