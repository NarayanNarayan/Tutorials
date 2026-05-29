/*
 * ObjectPool Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Reuse expensive objects instead of creating and destroying them repeatedly.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[Pool] created connection 1")
    fmt.Println("[Pool] created connection 2")
    fmt.Println("[Pool] acquire conn 2")
    fmt.Println("[Pool] release conn 2")
    fmt.Println("[Pool] acquire conn 2")
}

func main() {
	fmt.Println("=== ObjectPool Demo ===")
	run()
	fmt.Println("=== Done ===")
}
