# Go Tutorial - Complete Guide

Welcome to the comprehensive Go tutorial covering fundamentals through advanced topics including concurrency, generics, reflection, and runtime tooling.

## Table of Contents

1. [Basics](01-basics/) - Hello World, variables, types, constants, zero values
2. [Control Flow](02-control-flow/) - if/else, switch, loops, range, defer
3. [Functions](03-functions/) - Functions, closures, variadic, init, first-class functions
4. [Structs and Methods](04-structs-methods/) - Structs, receivers, embedding, struct tags
5. [Interfaces](05-interfaces/) - Implicit interfaces, type assertions, type switches
6. [Composite Types](06-composite-types/) - Arrays, slices, maps, strings, runes
7. [Pointers](07-pointers/) - Pointer basics, pointer receivers
8. [Error Handling](08-error-handling/) - errors, wrapping, Is/As, panic/recover
9. [Packages and Modules](09-packages-modules/) - Visibility, go.mod, workspaces
10. [Concurrency](10-concurrency/) - Goroutines, channels, select, worker pools, pipelines
11. [Sync and Context](11-sync-and-context/) - Mutex, WaitGroup, atomic, context
12. [Generics](12-generics/) - Type parameters, constraints, generic data structures
13. [Reflection](13-reflection/) - reflect package, struct field tags
14. [I/O and Encoding](14-io-and-encoding/) - io, bufio, JSON, text templates
15. [HTTP and Net](15-http-and-net/) - HTTP server, client, middleware
16. [Testing](16-testing/) - Table-driven tests, benchmarks, examples, fuzzing
17. [Database](17-database/) - database/sql patterns
18. [Advanced Runtime](18-advanced-runtime/) - build tags, embed, unsafe, cgo, race, pprof
19. [Idioms](19-idioms/) - Functional options, embedding, accept-interfaces/return-structs

## Documentation

- [docs/](docs/) - Architecture notes, concurrency model, module layout, design patterns, [idioms](docs/idioms/)
- [Design-Patterns/](../Design-Patterns/) - Cross-language GoF + beyond-GoF patterns

## Prerequisites

- Go 1.22 or higher
- Basic programming knowledge
- A terminal and text editor or IDE

## How to Run Examples

Each example file is a standalone `package main` program. Run one file at a time from its section folder:

```bash
cd 01-basics
go run HelloWorld.go
```

For tests:

```bash
cd 16-testing
go test -v
```

For race detection (see section 18):

```bash
go run -race Goroutines.go
```

## Quick Reference

### Types
- **Slice**: Dynamic array (`[]T`)
- **Map**: Hash table (`map[K]V`)
- **Channel**: Typed conduit for goroutines (`chan T`)
- **Interface**: Implicit contract satisfied by method sets

### Concurrency
- **Goroutine**: Lightweight thread (`go fn()`)
- **Channel**: Communication between goroutines
- **select**: Multiplex channel operations
- **context**: Cancellation and deadlines

### Errors
- Return `error` as last value
- Wrap with `fmt.Errorf("...: %w", err)`
- Inspect with `errors.Is` and `errors.As`

## Learning Path

1. Start with **Basics** and **Control Flow**
2. Learn **Functions** and **Structs/Methods**
3. Master **Interfaces** and **Composite Types**
4. Study **Pointers** and **Error Handling**
5. Understand **Packages and Modules**
6. Deep dive into **Concurrency** and **Sync/Context**
7. Explore **Generics** and **Reflection**
8. Use **I/O**, **HTTP**, and **Testing**
9. Finish with **Database** and **Advanced Runtime**

## Best Practices

- Handle every error explicitly
- Prefer composition and small interfaces
- Use `go fmt` and `go vet` regularly
- Document exported symbols
- Use the race detector during concurrent development
- Keep goroutine lifetimes tied to context cancellation

## Additional Resources

- [Go Documentation](https://go.dev/doc/)
- [Effective Go](https://go.dev/doc/effective_go)
- [Go by Example](https://gobyxample.com/)

---

Happy Learning!
