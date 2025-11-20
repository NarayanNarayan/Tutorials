# Iterators and Comparators in Java

This folder covers iteration mechanisms and comparison/sorting capabilities in Java.

## Topics Covered

1. **Iterator** - Basic iteration over collections
2. **ListIterator** - Bidirectional iteration for lists
3. **Comparator** - External comparison logic for sorting
4. **Comparable** - Natural ordering for objects

## Files

- `IteratorExamples.java` - Iterator interface, hasNext(), next(), remove()
- `ListIteratorExamples.java` - Bidirectional iteration, add(), set()
- `ComparatorExamples.java` - Comparator interface, custom sorting logic
- `ComparableExamples.java` - Comparable interface, natural ordering

## Key Concepts

### Iterator
- Universal iteration mechanism
- `hasNext()` - Check if more elements
- `next()` - Get next element
- `remove()` - Remove current element (optional)
- Fail-fast behavior

### ListIterator
- Extends Iterator for List collections
- Bidirectional iteration
- `hasPrevious()`, `previous()`
- `add()`, `set()` - Modify during iteration
- Index-based operations

### Comparator
- External comparison logic
- Used when you can't modify the class
- Multiple comparators for same class
- Functional interface (Java 8+)
- Can use lambda expressions

### Comparable
- Natural ordering for objects
- Implemented by the class itself
- `compareTo()` method
- Used by Collections.sort() and TreeSet/TreeMap

## Best Practices

1. Use Iterator for safe iteration and removal
2. Use ListIterator when you need bidirectional access
3. Implement Comparable for natural ordering
4. Use Comparator for custom or multiple orderings
5. Prefer Comparator when you can't modify the class
6. Use lambda expressions for simple comparators (Java 8+)
7. Be aware of fail-fast vs fail-safe iterators

## Common Use Cases

- **Iterator**: Iterating and removing elements safely
- **ListIterator**: Modifying list during iteration
- **Comparable**: Natural ordering (e.g., String, Integer)
- **Comparator**: Custom sorting, multiple orderings

