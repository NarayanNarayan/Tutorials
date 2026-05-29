/*
 * EventSourcing Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Persist state as a sequence of events rather than current snapshot only.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    events := []struct{ kind string; amt float64 }{{"Deposited", 100}, {"Withdrawn", 30}}
    bal := 0.0
    for _, e := range events {
        fmt.Println("[Store] append", e.kind)
        if e.kind == "Deposited" { bal += e.amt } else { bal -= e.amt }
    }
    fmt.Printf("[EventSourcing] rebuilt balance=$%.0f\n", bal)
}

func main() {
	fmt.Println("=== EventSourcing Demo ===")
	run()
	fmt.Println("=== Done ===")
}
