# Design Patterns in Go

> **GoF catalog (Singleton, Factory, Observer, all 23 patterns):** runnable cross-language examples live in [`Design-Patterns/`](../../Design-Patterns/) — see [`Design-Patterns/03-behavioral/Observer/Observer.go`](../../Design-Patterns/03-behavioral/Observer/Observer.go) and [`docs/real-world-usage.md`](../../Design-Patterns/docs/real-world-usage.md).

This document covers **idiomatic Go patterns** (not the classic Gang of Four class hierarchy style).

## Accept Interfaces, Return Structs

Functions should accept minimal interfaces and return concrete types:

```go
func Process(r io.Reader) (*Result, error)
```

## Small Interfaces

Define interfaces at the consumer, keep them small (1-2 methods):

```go
type Reader interface {
    Read(p []byte) (n int, err error)
}
```

## Composition Over Inheritance

Use struct embedding instead of class hierarchies:

```go
type Server struct {
    http.Server
    logger *log.Logger
}
```

## Functional Options

Configure structs with optional functions:

```go
func NewServer(opts ...Option) *Server
```

## Error Handling

- Return errors; do not panic for expected failures
- Wrap with context: `fmt.Errorf("load config: %w", err)`
- Use sentinel errors for `errors.Is` checks

## Concurrency Patterns

- Pass `context.Context` as first parameter
- Tie goroutine lifetime to context cancellation
- Close channels from the sender side only

See [04-structs-methods](../04-structs-methods/Embedding.go) and [05-interfaces](../05-interfaces/InterfaceDesign.go).

For Gang of Four runtime patterns with Go implementations, see the [Design-Patterns](../../Design-Patterns/) tutorial track.
