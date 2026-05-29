/*
 * TypeScript Idiom: Module Pattern
 * Encapsulate private state with closures; expose a public API.
 */

type Counter = {
  increment(): number;
  get(): number;
};

function createCounter(): Counter {
  let count = 0;
  return {
    increment() {
      count += 1;
      return count;
    },
    get() {
      return count;
    },
  };
}

function main(): void {
  console.log("=== Module Pattern Demo ===");
  const counter = createCounter();
  console.log("increment:", counter.increment());
  console.log("increment:", counter.increment());
  console.log("get:", counter.get());
  console.log("=== Done ===");
}

main();
