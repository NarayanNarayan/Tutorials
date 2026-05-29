# Functional Options

Configure structs with optional `Option` functions instead of large constructors or builders.

## Problem

Constructors like `NewServer(host, port, timeout, tls, logger, ...)` become unreadable and break when new options are added.

## Solution

```go
type Option func(*Server)

func WithPort(p int) Option {
    return func(s *Server) { s.port = p }
}

func NewServer(opts ...Option) *Server {
    s := &Server{port: 8080}
    for _, opt := range opts {
        opt(s)
    }
    return s
}
```

## In the Wild

- **gRPC Go**: dial options
- **Uber Zap**: `zap.New()` with `zap.AddCaller()`, etc.
- **Cobra CLI**: command configuration options

## Relation to GoF

Alternative to **Builder** — preferred idiomatic Go style.

See runnable: [`../../19-idioms/FunctionalOptions.go`](../../19-idioms/FunctionalOptions.go)
