/*
 * Hexagonal Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Isolate core application logic from external systems via ports and adapters.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    find := func(id int) string { fmt.Println("[Adapter] find", id); return "Ada" }
    fmt.Println("[API] user=", find(1))
}

func main() {
	fmt.Println("=== Hexagonal Demo ===")
	run()
	fmt.Println("=== Done ===")
}
