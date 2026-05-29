# Testing

Table-driven tests, benchmarks, examples, and fuzzing.

## Files

- `calc/math.go` - Code under test
- `calc/math_test.go` - Table-driven unit tests
- `calc/math_bench_test.go` - Benchmarks
- `calc/math_example_test.go` - Example functions for godoc
- `calc/math_fuzz_test.go` - Fuzz tests

## How to Run

```bash
cd calc
go test -v
go test -bench=.
go test -fuzz=FuzzAdd -fuzztime=5s
```
