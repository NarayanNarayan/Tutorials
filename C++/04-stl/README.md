# Standard Template Library (STL)

This folder covers STL containers, iterators, and algorithms.

## Topics Covered

1. **Sequence Containers** - vector, array, deque, list
2. **Associative Containers** - map, set, unordered_*, flat_map/flat_set (C++23)
3. **Container Adaptors** - stack, queue, priority_queue
4. **Iterators** - Categories, operations, invalidation
5. **Algorithms** - sort, find, transform, ranges algorithms

## Files

- `SequenceContainers.cpp` - vector, array, deque, list operations
- `AssociativeContainers.cpp` - Ordered/unordered maps and sets, flat containers
- `ContainerAdaptors.cpp` - stack, queue, priority_queue
- `Iterators.cpp` - Iterator types and usage
- `Algorithms.cpp` - STL and ranges algorithms

## Best Practices

1. Prefer `std::vector` as default container
2. Use `std::array` for fixed-size collections
3. Use `unordered_map` for average O(1) lookup when order doesn't matter
4. Use `flat_map`/`flat_set` (C++23) for cache-friendly sorted containers
5. Check iterator invalidation rules before modifying containers during iteration

## Common Pitfalls

- Iterator invalidation after insert/erase
- Using `list` when `vector` would be faster
- Forgetting that `map::operator[]` inserts default-constructed values
