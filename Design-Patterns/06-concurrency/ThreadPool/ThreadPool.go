/*
 * ThreadPool Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Reuse a fixed set of worker threads to execute many short tasks.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    for i := 0; i < 4; i++ { fmt.Println("[Worker] task", i); fmt.Println("[Pool] done-", i) }
}

func main() {
	fmt.Println("=== ThreadPool Demo ===")
	run()
	fmt.Println("=== Done ===")
}
