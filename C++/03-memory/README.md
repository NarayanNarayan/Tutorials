# Memory Management in C++

This folder covers manual and automatic memory management — essential for safe C++.

## Topics Covered

1. **Pointers and References** - Raw pointers, references, nullptr
2. **Dynamic Memory** - new/delete, arrays, common pitfalls
3. **RAII** - Resource Acquisition Is Initialization, Rule of Five
4. **Smart Pointers** - unique_ptr, shared_ptr, weak_ptr
5. **Move Semantics** - rvalue references, std::move, NRVO

## Files

- `PointersAndReferences.cpp` - Pointer arithmetic, references, nullptr
- `DynamicMemory.cpp` - new/delete, memory leaks, double delete
- `RAII.cpp` - Scope-bound resources, custom RAII wrappers
- `SmartPointers.cpp` - Modern ownership with smart pointers
- `MoveSemantics.cpp` - Move constructors, rvalue references

## Key Concepts

### RAII
Acquire resources in constructor, release in destructor. Scope exit guarantees cleanup.

### Rule of Five
If you define any of: destructor, copy ctor, copy assign, move ctor, move assign — consider all five.

### Rule of Zero
Prefer types where compiler-generated special members are correct (all members self-managing).

## Best Practices

1. Prefer smart pointers over raw `new`/`delete`
2. Use `std::make_unique` and `std::make_shared`
3. Never delete the same memory twice
4. Avoid dangling pointers and references
5. Use move semantics to avoid unnecessary copies

## Common Pitfalls

- Memory leaks from missing `delete`
- Dangling references to temporary objects
- Iterator/pointer invalidation after container modification
- Using `std::move` on objects still needed afterward
