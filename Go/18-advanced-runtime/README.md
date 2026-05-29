# Advanced Runtime

Build tags, embed, unsafe, cgo overview, race detector, and profiling.

## Files

- `BuildTags.go` - Build constraints documentation
- `EmbedFS.go` - embed.FS for static assets
- `UnsafeBasics.go` - unsafe.Pointer overview
- `CGOOverview.go` - CGO concepts (no C compiler required for demo)
- `RaceDetector.md` - Using -race flag
- `Profiling.md` - pprof and execution trace
- `Profiling.go` - Runnable profiling demo

## How to Run

```bash
go run EmbedFS.go
go run -race ../10-concurrency/Goroutines.go
```
