# Lambda Expressions in Java

This folder covers lambda expressions and functional programming features introduced in Java 8.

## Topics Covered

1. **Basic Lambda** - Syntax, basic usage, variable capture
2. **Functional Interfaces** - Built-in and custom functional interfaces
3. **Method References** - Shorthand for lambda expressions

## Files

- `BasicLambda.java` - Lambda syntax, basic examples, variable capture
- `FunctionalInterfaces.java` - Built-in functional interfaces (Predicate, Function, Consumer, Supplier, etc.)
- `MethodReferences.java` - Method reference types and usage

## Key Concepts

### Lambda Expression Syntax
```java
(parameters) -> expression
(parameters) -> { statements; }
```

### Functional Interface
- Interface with exactly one abstract method
- Can have default and static methods
- Annotated with @FunctionalInterface

### Built-in Functional Interfaces
- **Predicate<T>** - Test condition (boolean)
- **Function<T,R>** - Transform input to output
- **Consumer<T>** - Accept input, no return
- **Supplier<T>** - Provide value, no input
- **BiFunction<T,U,R>** - Two inputs, one output
- And many more...

### Method References
- **Static**: `ClassName::staticMethod`
- **Instance**: `instance::instanceMethod`
- **Constructor**: `ClassName::new`
- **Arbitrary**: `ClassName::instanceMethod`

## Best Practices

1. Use lambda expressions for short, single-purpose functions
2. Prefer method references when lambda just calls a method
3. Keep lambda expressions concise and readable
4. Use meaningful parameter names
5. Leverage built-in functional interfaces
6. Use @FunctionalInterface annotation for clarity

