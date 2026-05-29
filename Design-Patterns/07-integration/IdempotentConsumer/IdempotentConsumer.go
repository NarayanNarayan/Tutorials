/*
 * IdempotentConsumer Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Process the same message multiple times without duplicate side effects.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    seen := map[string]bool{}
    handle := func(id, body string) {
        if seen[id] { fmt.Println("[Consumer] duplicate", id, "— skip"); return }
        seen[id] = true
        fmt.Println("[Consumer] processed", id+":", body)
    }
    handle("m-1", "pay"); handle("m-1", "pay")
}

func main() {
	fmt.Println("=== IdempotentConsumer Demo ===")
	run()
	fmt.Println("=== Done ===")
}
