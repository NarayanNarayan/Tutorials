# Tests Index

Go test examples live in [16-testing/calc](../16-testing/calc/) following standard Go layout.

## Run Tests

```bash
cd ../16-testing/calc
go test -v
go test -bench=.
go test -race
go test -fuzz=FuzzAdd -fuzztime=5s
```

## Topics Covered

- Table-driven unit tests (`math_test.go`)
- Benchmarks (`math_bench_test.go`)
- Example functions for godoc (`math_example_test.go`)
- Fuzz testing (`math_fuzz_test.go`)
