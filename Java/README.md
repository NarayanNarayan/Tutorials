# Java Tutorial - Complete Guide

Welcome to the comprehensive Java tutorial covering all major features and concepts of the Java programming language.

## Table of Contents

1. [Keywords](#01-keywords) - final, static, volatile, atomic, and other special keywords
2. [Object-Oriented Programming](#02-oop) - Classes, Inheritance, Polymorphism, Encapsulation, Abstraction, Interfaces
3. [Collections](#03-collections) - Lists, Sets, Maps, Queues, and Collection Interfaces
4. [Iterators and Comparators](#04-iterators-comparators) - Iterator, ListIterator, Comparator, Comparable
5. [Lambda Expressions](#05-lambda-expressions) - Lambda syntax, Functional Interfaces, Method References
6. [Streams](#06-streams) - Stream API, Intermediate/Terminal Operations, Parallel Streams
7. [New Features](#07-new-features) - Features from Java 8, 9, 11, 14, 17, 21+
8. [Multithreading](#08-multithreading) - Threads, Executors, Futures, Virtual Threads, Structured Concurrency
9. [Synchronization](#09-synchronization) - Synchronized blocks, Locks, Semaphores, ThreadLocal, Scoped Values
10. [Idioms](#10-idioms) - Dependency injection, try-with-resources

## Design Patterns

- [Design-Patterns/](../Design-Patterns/) - Cross-language GoF + beyond-GoF (81 patterns)
- [docs/idioms/](docs/idioms/) - Java-specific idiom guides

## Prerequisites

- Java Development Kit (JDK) 17 or higher recommended
- Basic understanding of programming concepts
- A text editor or IDE (IntelliJ IDEA, Eclipse, VS Code, etc.)

## How to Run Examples

1. Navigate to the specific topic folder
2. Compile the Java file: `javac Filename.java`
3. Run the compiled class: `java Filename`

For example:
```bash
cd 01-keywords
javac FinalKeyword.java
java FinalKeyword
```

## Quick Reference

### Keywords
- **final**: Immutable variables, methods, and classes
- **static**: Class-level members
- **volatile**: Ensures visibility across threads
- **atomic**: Thread-safe operations without locks

### OOP Concepts
- **Encapsulation**: Data hiding with access modifiers
- **Inheritance**: Code reuse through class hierarchy
- **Polymorphism**: One interface, multiple implementations
- **Abstraction**: Hiding implementation details

### Collections
- **List**: Ordered, allows duplicates (ArrayList, LinkedList)
- **Set**: No duplicates (HashSet, TreeSet)
- **Map**: Key-value pairs (HashMap, TreeMap)
- **Queue**: FIFO data structure

### Concurrency
- **Threads**: Lightweight processes
- **Synchronization**: Coordinating thread access
- **Virtual Threads**: Lightweight threads (Java 21+)
- **Structured Concurrency**: Structured task management (Java 21+)

## Learning Path

1. Start with **Keywords** to understand Java fundamentals
2. Learn **OOP** concepts for object-oriented design
3. Explore **Collections** for data structures
4. Master **Iterators and Comparators** for data manipulation
5. Learn **Lambda Expressions** for functional programming
6. Use **Streams** for declarative data processing
7. Check **New Features** for modern Java capabilities
8. Understand **Multithreading** for concurrent programming
9. Study **Synchronization** for thread safety

## Best Practices

- Always use meaningful variable and class names
- Follow Java naming conventions
- Write comments for complex logic
- Handle exceptions appropriately
- Use appropriate access modifiers
- Prefer composition over inheritance when possible
- Use streams for data processing when applicable
- Consider thread safety in concurrent applications

## Additional Resources

- [Oracle Java Documentation](https://docs.oracle.com/javase/)
- [Java Tutorials by Oracle](https://docs.oracle.com/javase/tutorial/)
- [Effective Java by Joshua Bloch](https://www.oracle.com/technical-resources/articles/java/effectivejava.html)

---

Happy Learning! 🚀

