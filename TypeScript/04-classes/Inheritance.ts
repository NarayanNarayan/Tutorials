/**
 * Demonstrates Inheritance in TypeScript
 *
 * Key concepts:
 * - extends keyword
 * - super for parent constructor and methods
 * - Method overriding
 * - instanceof checks
 */

class Animal {
  constructor(protected name: string) {}

  speak(): string {
    return `${this.name} makes a sound`;
  }
}

class Dog extends Animal {
  constructor(name: string, public breed: string) {
    super(name);
  }

  override speak(): string {
    return `${this.name} barks`;
  }

  fetch(item: string): string {
    return `${this.name} fetches the ${item}`;
  }
}

class Cat extends Animal {
  override speak(): string {
    return `${this.name} meows`;
  }
}

function demonstrateInheritance(): void {
  console.log("--- Inheritance ---");

  const dog = new Dog("Buddy", "Labrador");
  const cat = new Cat("Whiskers");

  console.log(dog.speak());
  console.log(cat.speak());
  console.log(dog.fetch("ball"));
  console.log();
}

function demonstratePolymorphism(): void {
  console.log("--- Polymorphism ---");

  const animals: Animal[] = [new Dog("Max", "Shepherd"), new Cat("Luna")];

  for (const animal of animals) {
    console.log(animal.speak());
  }
  console.log();
}

function main(): void {
  console.log("=== Inheritance ===\n");
  demonstrateInheritance();
  demonstratePolymorphism();
}

main();
