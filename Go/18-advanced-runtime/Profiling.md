# Profiling

Go provides built-in profiling via runtime/pprof and net/http/pprof.

## CPU Profile

```bash
go run Profiling.go
go tool pprof cpu.prof
```

Interactive commands in pprof: `top`, `list`, `web`

## Memory Profile

```go
import _ "net/http/pprof"
// http.ListenAndServe(":6060", nil)
```

```bash
go tool pprof http://localhost:6060/debug/pprof/heap
```

## Execution Trace

```bash
go test -trace=trace.out
go tool trace trace.out
```

## Benchmark CPU Profile

```bash
go test -bench=. -cpuprofile=cpu.prof
go tool pprof cpu.prof
```
