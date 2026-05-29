# Go Concurrency Model

## Philosophy

Go follows CSP (Communicating Sequential Processes): **share memory by communicating, do not communicate by sharing memory.**

Prefer channels to pass ownership of data between goroutines. Use `sync` primitives when shared state is unavoidable.

## Goroutines

- Lightweight: start with `go fn()`
- Scheduled by the Go runtime on OS threads (M) attached to logical processors (P)
- G-M-P model: Goroutine (G) runs on Machine/thread (M) bound to Processor (P)

## Channels

| Type | Behavior |
|------|----------|
| Unbuffered | Sender blocks until receiver ready (synchronization) |
| Buffered | Sends block only when buffer is full |

Use directional types (`chan<-`, `<-chan`) in function signatures to document intent.

## Select

`select` multiplexes channel operations—use for timeouts, cancellation, and merging streams.

## Sync Package

Use when channels are awkward:

- `Mutex` / `RWMutex` - exclusive shared access
- `WaitGroup` - wait for goroutines to finish
- `Once` - one-time initialization
- `atomic` - lock-free counters

## Context

`context.Context` propagates cancellation, deadlines, and request-scoped values across API boundaries.

## Common Patterns

- **Worker pool**: N goroutines reading from `jobs` channel
- **Pipeline**: stages connected by channels
- **Fan-out / Fan-in**: parallel workers, merge results

See [10-concurrency](../10-concurrency/) and [11-sync-and-context](../11-sync-and-context/) for examples.
