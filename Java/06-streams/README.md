# Java Streams

This folder covers the Java Streams API introduced in Java 8 for functional-style data processing.

## Topics Covered

1. **Basic Streams** - Creating streams, basic operations
2. **Intermediate Operations** - filter, map, flatMap, distinct, sorted, etc.
3. **Terminal Operations** - collect, forEach, reduce, findFirst, etc.
4. **Parallel Streams** - Parallel processing for performance
5. **Parallel Streams Advanced** - Advanced parallel stream concepts

## Files

- `BasicStreams.java` - Stream creation, basic operations
- `IntermediateOperations.java` - filter, map, flatMap, distinct, sorted, limit, skip
- `TerminalOperations.java` - collect, forEach, reduce, findFirst, anyMatch, allMatch
- `ParallelStreams.java` - Basic parallel stream usage
- `ParallelStreamsAdvanced.java` - Advanced parallel stream concepts

## Key Concepts

### Stream Pipeline
1. **Source** - Create stream from collection, array, etc.
2. **Intermediate Operations** - Transform stream (lazy, returns stream)
3. **Terminal Operation** - Produce result (eager, consumes stream)

### Intermediate Operations (Lazy)
- **filter()** - Filter elements
- **map()** - Transform elements
- **flatMap()** - Flatten nested structures
- **distinct()** - Remove duplicates
- **sorted()** - Sort elements
- **limit()** - Limit number of elements
- **skip()** - Skip elements

### Terminal Operations (Eager)
- **collect()** - Collect to collection
- **forEach()** - Perform action on each element
- **reduce()** - Reduce to single value
- **findFirst()** - Find first element
- **anyMatch()** - Check if any matches
- **allMatch()** - Check if all match
- **count()** - Count elements

### Parallel Streams
- Use `parallelStream()` or `parallel()`
- Automatic parallelization
- Thread-safe operations
- Consider overhead vs benefit

## Best Practices

1. Use streams for declarative data processing
2. Prefer method references over lambdas when possible
3. Use parallel streams for large datasets
4. Be aware of stateful operations in parallel streams
5. Use appropriate collectors for collection operations
6. Chain operations for readability
7. Consider performance implications

