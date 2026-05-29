/*
 * OptimisticUI Pattern (08-frontend)
 * Theme: UI state and data flow
 * Update UI immediately assuming success; rollback on failure.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    likes := 10
    prev := likes
    likes++
    fmt.Println("[UI] optimistic likes=", likes)
    likes = prev
    fmt.Println("[UI] rollback likes=", likes)
}

func main() {
	fmt.Println("=== OptimisticUI Demo ===")
	run()
	fmt.Println("=== Done ===")
}
