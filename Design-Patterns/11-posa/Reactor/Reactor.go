/*
 * Reactor Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Demultiplex events synchronously and dispatch to handlers (reactive event loop).
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[Reactor] demux read")
    fmt.Println("[Handler] socket readable")
}

func main() {
	fmt.Println("=== Reactor Demo ===")
	run()
	fmt.Println("=== Done ===")
}
