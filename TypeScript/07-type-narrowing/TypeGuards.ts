/**
 * Demonstrates Type Guards in TypeScript
 *
 * Key concepts:
 * - typeof guards
 * - instanceof guards
 * - in operator guards
 * - Custom type predicates (is)
 */

class Fish {
  swim(): string {
    return "swimming";
  }
}

class Bird {
  fly(): string {
    return "flying";
  }
}

function isFish(pet: Fish | Bird): pet is Fish {
  return pet instanceof Fish;
}

function printValue(value: string | number): void {
  if (typeof value === "string") {
    console.log(`  string: "${value.toUpperCase()}"`);
  } else {
    console.log(`  number: ${value.toFixed(2)}`);
  }
}

function move(pet: Fish | Bird): void {
  if (isFish(pet)) {
    console.log(`  Fish is ${pet.swim()}`);
  } else {
    console.log(`  Bird is ${pet.fly()}`);
  }
}

function demonstrateTypeof(): void {
  console.log("--- typeof Guard ---");
  printValue("hello");
  printValue(42.567);
  console.log();
}

function demonstrateInstanceof(): void {
  console.log("--- instanceof Guard ---");
  move(new Fish());
  move(new Bird());
  console.log();
}

function demonstrateInOperator(): void {
  console.log("--- in Operator ---");

  type Admin = { role: "admin"; permissions: string[] };
  type User = { role: "user"; name: string };
  type Account = Admin | User;

  function describe(account: Account): void {
    if ("permissions" in account) {
      console.log(`  Admin with ${account.permissions.length} permissions`);
    } else {
      console.log(`  User: ${account.name}`);
    }
  }

  describe({ role: "admin", permissions: ["read", "write"] });
  describe({ role: "user", name: "Alice" });
  console.log();
}

function main(): void {
  console.log("=== Type Guards ===\n");
  demonstrateTypeof();
  demonstrateInstanceof();
  demonstrateInOperator();
}

main();
