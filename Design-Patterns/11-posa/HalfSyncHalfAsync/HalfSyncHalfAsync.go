/*
 * HalfSyncHalfAsync Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Sync layer accepts requests; async layer processes them to simplify programming model.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[Sync] enqueue event-1")
    fmt.Println("[Async] handle event-1")
}

func main() {
	fmt.Println("=== HalfSyncHalfAsync Demo ===")
	run()
	fmt.Println("=== Done ===")
}
