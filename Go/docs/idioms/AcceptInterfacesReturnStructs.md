# Accept Interfaces, Return Structs

Functions should accept minimal interfaces and return concrete types.

## Problem

Returning interfaces hides implementation details unnecessarily and complicates testing/mocking at the wrong boundary.

## Solution

```go
// Good: accept io.Reader interface, return concrete *Result
func Process(r io.Reader) (*Result, error)

// Define small interfaces at the consumer
type Reader interface {
    Read(p []byte) (n int, err error)
}
```

## In the Wild

- **Standard library**: `io.Copy`, `json.NewDecoder`
- **Go proverb**: "The bigger the interface, the weaker the abstraction"

## Relation to GoF

Supports **Strategy** and **Adapter** with minimal coupling.

See: [`../../05-interfaces/InterfaceDesign.go`](../../05-interfaces/InterfaceDesign.go), [`../../19-idioms/AcceptInterfacesReturnStructs.go`](../../19-idioms/AcceptInterfacesReturnStructs.go)
