/*
 * CircuitBreaker Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Prevent cascading failures by stopping calls to failing dependencies.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    state := "CLOSED"
    failures := 0
    trip := func() { failures++; if failures >= 2 { state = "OPEN"; fmt.Println("[CircuitBreaker] OPEN") } }
    trip(); trip()
    if state == "OPEN" { fmt.Println("[CircuitBreaker] OPEN — fast fail") }
}

func main() {
	fmt.Println("=== CircuitBreaker Demo ===")
	run()
	fmt.Println("=== Done ===")
}
