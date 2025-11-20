# Object-Oriented Programming in Java

This folder covers the four pillars of Object-Oriented Programming (OOP) in Java.

## Topics Covered

1. **Classes and Objects** - Building blocks of OOP
2. **Inheritance** - Code reuse through class hierarchy
3. **Polymorphism** - One interface, multiple implementations
4. **Encapsulation** - Data hiding and access control
5. **Abstraction** - Hiding implementation details
6. **Interfaces** - Contracts for classes to implement

## Files

- `ClassesAndObjects.java` - Basic class structure, constructors, methods
- `Inheritance.java` - extends keyword, super, method overriding
- `Polymorphism.java` - Runtime and compile-time polymorphism
- `Encapsulation.java` - Access modifiers, getters, setters
- `Abstraction.java` - Abstract classes and methods
- `Interfaces.java` - Interface definition, implementation, default methods

## The Four Pillars of OOP

### 1. Encapsulation
- Bundling data and methods together
- Controlling access through access modifiers
- Protecting data integrity
- Example: Private fields with public getters/setters

### 2. Inheritance
- Creating new classes based on existing classes
- Code reuse and hierarchical relationships
- `extends` keyword in Java
- Example: `class Dog extends Animal`

### 3. Polymorphism
- One interface, multiple forms
- Method overriding (runtime polymorphism)
- Method overloading (compile-time polymorphism)
- Example: `Animal animal = new Dog(); animal.makeSound();`

### 4. Abstraction
- Hiding implementation details
- Showing only essential features
- Abstract classes and interfaces
- Example: Abstract `Shape` class with `calculateArea()` method

## Key Concepts

### Access Modifiers
- **public**: Accessible from anywhere
- **private**: Accessible only within the class
- **protected**: Accessible within package and subclasses
- **default (package-private)**: Accessible within the same package

### Method Overriding vs Overloading
- **Overriding**: Same method signature in subclass (runtime polymorphism)
- **Overloading**: Same method name, different parameters (compile-time polymorphism)

### Abstract Classes vs Interfaces
- **Abstract Class**: Can have concrete methods, constructors, instance variables
- **Interface**: Only method signatures (before Java 8), can have default/static methods

## Best Practices

1. Use meaningful class and method names
2. Follow single responsibility principle
3. Prefer composition over inheritance when appropriate
4. Use access modifiers appropriately
5. Keep classes focused and cohesive
6. Use interfaces for contracts
7. Use abstract classes for shared implementation

