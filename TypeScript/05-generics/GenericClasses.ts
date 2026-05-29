/**
 * Demonstrates Generic Classes in TypeScript
 *
 * Key concepts:
 * - Generic class definitions
 * - Type parameters on class fields and methods
 * - Generic interfaces implemented by generic classes
 */

interface Stack<T> {
  push(item: T): void;
  pop(): T | undefined;
  peek(): T | undefined;
  size(): number;
}

class ArrayStack<T> implements Stack<T> {
  private items: T[] = [];

  push(item: T): void {
    this.items.push(item);
  }

  pop(): T | undefined {
    return this.items.pop();
  }

  peek(): T | undefined {
    return this.items[this.items.length - 1];
  }

  size(): number {
    return this.items.length;
  }
}

class Box<T> {
  constructor(private value: T) {}

  getValue(): T {
    return this.value;
  }

  map<U>(fn: (val: T) => U): Box<U> {
    return new Box(fn(this.value));
  }
}

function demonstrateGenericStack(): void {
  console.log("--- Generic Stack ---");

  const numberStack = new ArrayStack<number>();
  numberStack.push(1);
  numberStack.push(2);
  numberStack.push(3);

  console.log(`peek: ${numberStack.peek()}, size: ${numberStack.size()}`);
  console.log(`pop: ${numberStack.pop()}, pop: ${numberStack.pop()}`);
  console.log();
}

function demonstrateGenericBox(): void {
  console.log("--- Generic Box ---");

  const box = new Box(10);
  const doubled = box.map((n) => n * 2);
  console.log(`original: ${box.getValue()}, doubled: ${doubled.getValue()}`);
  console.log();
}

function main(): void {
  console.log("=== Generic Classes ===\n");
  demonstrateGenericStack();
  demonstrateGenericBox();
}

main();
