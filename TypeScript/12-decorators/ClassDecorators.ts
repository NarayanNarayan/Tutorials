/**
 * Demonstrates Class Decorators in TypeScript
 *
 * Key concepts:
 * - Class decorator factory
 * - Modifying or replacing class constructor
 * - Sealed pattern with decorators
 */

function sealed(constructor: Function): void {
  Object.seal(constructor);
  Object.seal(constructor.prototype);
}

function logged(name: string) {
  return function (constructor: new (...args: any[]) => any): any {
    return class extends constructor {
      constructor(...args: any[]) {
        console.log(`  Creating instance of ${name}`);
        super(...args);
      }
    };
  };
}

@sealed
@logged("UserService")
class UserService {
  constructor(private dbUrl: string) {}

  getUsers(): string[] {
    return ["Alice", "Bob"];
  }
}

function demonstrateClassDecorators(): void {
  console.log("--- Class Decorators ---");

  const service = new UserService("postgres://localhost");
  console.log("  users:", service.getUsers().join(", "));
  console.log();
}

function main(): void {
  console.log("=== Class Decorators ===\n");
  demonstrateClassDecorators();
}

main();
