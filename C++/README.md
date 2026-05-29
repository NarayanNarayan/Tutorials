# C++ Tutorial - Complete Guide (C++23)

Welcome to the comprehensive C++ tutorial covering fundamentals through advanced topics, targeting the C++23 standard.

## Table of Contents

1. [Basics](#01-basics) - Variables, types, operators, control flow, functions, namespaces
2. [Object-Oriented Programming](#02-oop) - Classes, inheritance, polymorphism, encapsulation, abstraction
3. [Memory Management](#03-memory) - Pointers, RAII, smart pointers, move semantics
4. [STL](#04-stl) - Containers, iterators, algorithms, flat_map/flat_set
5. [Templates](#05-templates) - Function/class templates, concepts, SFINAE, variadic templates
6. [Modern C++](#06-modern-cpp) - Lambdas, optional/variant, expected, ranges, coroutines
7. [Exceptions & I/O](#07-exceptions-io) - Exception handling, file I/O, print/format
8. [Multithreading](#08-multithreading) - Threads, mutexes, condition variables, async, atomics
9. [Advanced Topics](#09-advanced) - Perfect forwarding, CRTP, allocators, memory model, design patterns
10. [C++ Standards](#10-cpp-standards) - Feature timeline from C++11 through C++23
11. [Idioms](#11-idioms) - PIMPL (see also RAII in 03-memory, CRTP in 09-advanced)

## Design Patterns

- [Design-Patterns/](../Design-Patterns/) - Cross-language GoF + beyond-GoF (81 patterns)
- [11-idioms/](11-idioms/) - PIMPL and idiom index

## Prerequisites

- C++23-capable compiler: GCC 13+, Clang 16+, or Apple Clang 17+
- Basic understanding of programming concepts
- A text editor or IDE (VS Code, CLion, Xcode, etc.)

## How to Run Examples

Each example is a self-contained `.cpp` file with a `main()` function.

```bash
cd 01-basics
g++ -std=c++23 -Wall -Wextra -o VariablesAndTypes VariablesAndTypes.cpp
./VariablesAndTypes
```

Alternative with Clang:

```bash
clang++ -std=c++23 -Wall -Wextra -o VariablesAndTypes VariablesAndTypes.cpp
./VariablesAndTypes
```

## Quick Reference

### Memory & Ownership
- **RAII**: Resources acquired in constructor, released in destructor
- **unique_ptr**: Exclusive ownership, move-only
- **shared_ptr**: Shared ownership with reference counting
- **move semantics**: Transfer resources without copying

### OOP
- **Encapsulation**: Data hiding with access specifiers
- **Inheritance**: Code reuse through class hierarchy
- **Polymorphism**: Virtual functions for runtime dispatch
- **Abstraction**: Pure virtual classes define interfaces

### Modern C++ (C++23)
- **std::print/println**: Type-safe formatted output
- **std::expected**: Value-or-error without exceptions
- **std::generator**: Lazy coroutine-based sequences
- **Concepts**: Compile-time interface constraints
- **Ranges**: Composable lazy algorithm pipelines

### Concurrency
- **std::thread / std::jthread**: OS threads (jthread auto-joins)
- **std::mutex**: Mutual exclusion
- **std::atomic**: Lock-free thread-safe operations
- **std::async / std::future**: Task-based parallelism

## Learning Path

1. Start with **Basics** for C++ syntax and fundamentals
2. Learn **OOP** for object-oriented design
3. Master **Memory Management** — critical for safe C++
4. Explore the **STL** for containers and algorithms
5. Study **Templates** and **Concepts** for generic programming
6. Use **Modern C++** features (ranges, expected, coroutines)
7. Handle **Exceptions & I/O** for robust programs
8. Understand **Multithreading** for concurrent code
9. Dive into **Advanced Topics** for deep C++ knowledge
10. Review **C++ Standards** for the feature evolution timeline

## Best Practices

- Prefer RAII and smart pointers over raw `new`/`delete`
- Use `const` and `constexpr` wherever possible
- Follow the Rule of Zero — let the compiler generate special members
- Use range-based for loops and algorithms over manual loops
- Prefer `std::expected` or exceptions for error handling, not error codes
- Mark functions `noexcept` when they cannot throw
- Use concepts to constrain templates instead of SFINAE when possible
- Avoid premature optimization; measure first

## Additional Resources

- [cppreference.com](https://en.cppreference.com/)
- [C++ Core Guidelines](https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines)
- [ISO C++ Standards](https://isocpp.org/std/the-standard)

---

Happy Learning!
