/*
 * MapReduce Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Process large datasets by map (transform) and reduce (aggregate) phases.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    words := []string{"hello", "world", "hello", "map"}
    fmt.Println("[Map] emitted", len(words), "pairs")
    counts := map[string]int{}
    for _, w := range words { counts[w]++ }
    fmt.Println("[Reduce]", counts)
}

func main() {
	fmt.Println("=== MapReduce Demo ===")
	run()
	fmt.Println("=== Done ===")
}
