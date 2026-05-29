# Templates in C++

Generic programming with templates, concepts, and metaprogramming.

## Files

- `FunctionTemplates.cpp` - Template functions, type deduction
- `ClassTemplates.cpp` - Template classes, member templates
- `TemplateSpecialization.cpp` - Full and partial specialization
- `VariadicTemplates.cpp` - Parameter packs, fold expressions
- `Concepts.cpp` - C++20 concepts and requires clauses
- `SFINAEAndTypeTraits.cpp` - enable_if, type_traits, when to use concepts

## Best Practices

1. Prefer concepts over SFINAE for constraints
2. Put template definitions in headers (or use explicit instantiation)
3. Use `auto` return type deduction where appropriate
4. Keep template interfaces minimal and well-constrained
