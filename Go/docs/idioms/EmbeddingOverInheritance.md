# Embedding Over Inheritance

Use struct embedding to compose behavior instead of class inheritance.

## Problem

Deep inheritance hierarchies are fragile and hard to refactor.

## Solution

```go
type Server struct {
    http.Server
    logger *log.Logger
}

func (s *Server) Start() error {
    s.logger.Println("starting")
    return s.ListenAndServe()
}
```

## In the Wild

- **HTTP middleware**: wrapping handlers
- **Embedding `sync.Mutex`**: lock promotion on structs

## Relation to GoF

Composition over inheritance — complements **Decorator** and **Composite**.

See: [`../../04-structs-methods/Embedding.go`](../../04-structs-methods/Embedding.go), [`../../19-idioms/EmbeddingOverInheritance.go`](../../19-idioms/EmbeddingOverInheritance.go)
