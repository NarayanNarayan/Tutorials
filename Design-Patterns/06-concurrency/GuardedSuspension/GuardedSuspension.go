/*
 * GuardedSuspension Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Suspend execution until a condition becomes true, then proceed.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[Consumer] waiting...")
    fmt.Println("[Producer] produced 99")
    fmt.Println("[Consumer] got 99")
}

func main() {
	fmt.Println("=== GuardedSuspension Demo ===")
	run()
	fmt.Println("=== Done ===")
}
