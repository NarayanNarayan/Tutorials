# Concurrency

Goroutines, channels, select, and common concurrency patterns.

## Files

- `Goroutines.go` - go keyword, anonymous goroutines
- `Channels.go` - Unbuffered channels, synchronization
- `BufferedChannels.go` - Buffered channels, capacity
- `Select.go` - select, default, timeouts
- `WorkerPool.go` - Fixed worker pool pattern
- `Pipeline.go` - Stage-based pipelines
- `FanInFanOut.go` - Fan-in and fan-out patterns

## How to Run

```bash
go run Goroutines.go
go run -race Channels.go
```
