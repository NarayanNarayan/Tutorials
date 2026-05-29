/*
 * Bulkhead Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Isolate resources so failure in one pool does not exhaust all resources.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    acquire := func(name string, used, limit *int) bool {
        if *used >= *limit { fmt.Println("[Bulkhead]", name, "pool full"); return false }
        *used++; fmt.Printf("[Bulkhead] %s acquired (%d/%d)\n", name, *used, *limit); return true
    }
    c, limit := 0, 2
    acquire("critical", &c, &limit); acquire("critical", &c, &limit); acquire("critical", &c, &limit)
}

func main() {
	fmt.Println("=== Bulkhead Demo ===")
	run()
	fmt.Println("=== Done ===")
}
