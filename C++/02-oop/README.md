# Object-Oriented Programming in C++

This folder covers OOP concepts in C++ including the four pillars and advanced inheritance.

## Topics Covered

1. **Classes and Objects** - Constructors, destructors, Rule of Zero/Three/Five
2. **Inheritance** - Base/derived classes, access specifiers, override, final
3. **Polymorphism** - Virtual functions, dynamic dispatch, vtable
4. **Encapsulation** - Access specifiers, getters/setters
5. **Abstraction** - Pure virtual classes, interfaces
6. **Operator Overloading** - Custom operators for user-defined types
7. **Multiple Inheritance** - Diamond problem, virtual inheritance

## Files

- `ClassesAndObjects.cpp` - Class structure, ctors, dtors, special members
- `Inheritance.cpp` - extends, protected, method overriding
- `Polymorphism.cpp` - Virtual functions, upcasting, dynamic_cast
- `Encapsulation.cpp` - private/protected/public, data hiding
- `Abstraction.cpp` - Abstract base classes, pure virtual methods
- `OperatorOverloading.cpp` - Overloading +, <<, ==, etc.
- `MultipleInheritance.cpp` - Multiple bases, virtual inheritance

## The Four Pillars

### Encapsulation
Bundle data and methods; control access via `private`, `protected`, `public`.

### Inheritance
Reuse code through `class Derived : public Base`.

### Polymorphism
Runtime dispatch via `virtual` functions and base-class pointers.

### Abstraction
Define interfaces with pure virtual (`= 0`) methods.

## Best Practices

1. Follow Rule of Zero — use RAII members, avoid manual resource management
2. Mark destructors `virtual` in polymorphic base classes
3. Use `override` and `final` explicitly (C++11)
4. Prefer composition over inheritance
5. Use `= default` and `= delete` for special members

## Common Pitfalls

- Slicing: assigning derived object to base by value loses derived data
- Missing virtual destructor causes undefined behavior when deleting via base pointer
- Diamond inheritance without virtual inheritance causes ambiguity
