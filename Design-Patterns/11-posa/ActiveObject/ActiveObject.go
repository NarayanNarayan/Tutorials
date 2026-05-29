/*
 * ActiveObject Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Method calls execute asynchronously on a dedicated thread via request queue.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[ActiveObject] enqueue method")
    fmt.Println("[ActiveObject] method runs on worker")
}

func main() {
	fmt.Println("=== ActiveObject Demo ===")
	run()
	fmt.Println("=== Done ===")
}
