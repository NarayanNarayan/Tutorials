# Race Detector

The Go race detector finds data races at runtime.

## Usage

```bash
go run -race Goroutines.go
go test -race ./...
```

## What It Detects

- Concurrent access to the same variable
- At least one access is a write
- No proper synchronization

## Example

Run concurrent examples with `-race` to catch unsynchronized shared state.

## CI Integration

Add `-race` to your test pipeline for packages that use concurrency.

## Limitations

- Runtime overhead (5-10x slower)
- Only detects races that actually occur during execution
