# Java Keywords Tutorial

This folder covers special keywords in Java that have specific meanings and behaviors.

## Topics Covered

1. **final** - Used for constants, preventing method overriding, and preventing inheritance
2. **static** - Class-level members shared across all instances
3. **volatile** - Ensures variable visibility across threads
4. **Atomic Classes** - Thread-safe operations without explicit synchronization
5. **Other Keywords** - transient, native, synchronized, strictfp, etc.

## Files

- `FinalKeyword.java` - Demonstrates final variables, methods, and classes
- `StaticKeyword.java` - Shows static variables, methods, blocks, and nested classes
- `VolatileKeyword.java` - Explains volatile keyword for thread visibility
- `AtomicClasses.java` - Examples of atomic operations
- `OtherKeywords.java` - Covers transient, native, synchronized, and other keywords

## Key Concepts

### final Keyword
- **final variable**: Cannot be reassigned after initialization
- **final method**: Cannot be overridden in subclasses
- **final class**: Cannot be extended

### static Keyword
- **static variable**: Belongs to the class, not instances
- **static method**: Can be called without creating an object
- **static block**: Executes when class is loaded
- **static nested class**: Nested class that doesn't need outer class instance

### volatile Keyword
- Ensures that reads and writes to a variable go directly to main memory
- Prevents compiler optimizations that might cache the value
- Useful for flags and simple shared state

### Atomic Classes
- Provide thread-safe operations on single variables
- Use compare-and-swap (CAS) operations
- Examples: AtomicInteger, AtomicLong, AtomicReference

## Best Practices

1. Use `final` for constants and immutable references
2. Use `static` sparingly - prefer instance members when possible
3. Use `volatile` only for simple flags, not for complex state
4. Prefer atomic classes over synchronized blocks for single variable operations
5. Understand the memory model implications of volatile

