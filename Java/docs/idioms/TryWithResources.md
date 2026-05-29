# Try-With-Resources

Automatic resource cleanup using `AutoCloseable` and the `try-with-resources` statement.

## Problem

Manual `finally` blocks for closing streams, connections, and locks are error-prone.

## Solution

```java
try (var in = Files.newInputStream(path);
     var out = Files.newOutputStream(outPath)) {
    in.transferTo(out);
} // close() called automatically
```

## In the Wild

- **JDBC**: try-with-resources on `Connection`, `Statement`
- **Java NIO**: `Files`, `Stream` closeable types

## Relation to GoF

RAII-style idiom; pairs with **Scope Guard** concept in C++.

See: [`../../10-idioms/TryWithResources.java`](../../10-idioms/TryWithResources.java)
