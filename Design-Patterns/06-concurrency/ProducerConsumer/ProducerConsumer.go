/*
 * ProducerConsumer Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Decouple data production from consumption via a shared buffer.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    q := []string{}
    for i := 0; i < 3; i++ { q = append(q, fmt.Sprintf("task-%d", i)); fmt.Println("[Producer]", q[i]) }
    for len(q) > 0 { fmt.Println("[Consumer]", q[0]); q = q[1:] }
}

func main() {
	fmt.Println("=== ProducerConsumer Demo ===")
	run()
	fmt.Println("=== Done ===")
}
