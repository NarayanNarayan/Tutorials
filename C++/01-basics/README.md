# C++ Basics

This folder covers fundamental C++ syntax and building blocks.

## Topics Covered

1. **Variables and Types** - Fundamental types, auto, const, constexpr, string/string_view
2. **Operators** - Arithmetic, logical, bitwise, assignment, comparison
3. **Control Flow** - if/switch, loops, range-for, structured bindings
4. **Functions** - Overloading, default arguments, inline, attributes
5. **Namespaces** - namespace declaration, using, anonymous namespaces

## Files

- `VariablesAndTypes.cpp` - Data types, auto, const, constexpr, strings
- `Operators.cpp` - All operator categories with examples
- `ControlFlow.cpp` - Conditionals, loops, structured bindings
- `Functions.cpp` - Function overloading, defaults, inline functions
- `Namespaces.cpp` - Namespace organization and resolution

## Key Concepts

### Fundamental Types
- **Integer**: `int`, `long`, `size_t` (use `size_t` for sizes)
- **Floating**: `float`, `double`
- **Character**: `char`, `wchar_t`, `char8_t`, `char16_t`, `char32_t`
- **Boolean**: `bool`
- **Void**: `void` (no value)

### const vs constexpr
- **const**: Value cannot change after initialization
- **constexpr**: Value computable at compile time

### auto
- Compiler deduces type from initializer
- Use when type is obvious or verbose

## Best Practices

1. Initialize variables at declaration
2. Prefer `std::string_view` over `const std::string&` for read-only string parameters
3. Use `size_t` or `std::size_t` for sizes and indices
4. Prefer range-based for loops
5. Use meaningful names following camelCase or snake_case consistently

## Common Pitfalls

- Uninitialized variables contain garbage values
- Integer overflow is undefined for signed types
- `using namespace std;` in headers pollutes the global namespace
- Narrowing conversions with brace initialization are errors
