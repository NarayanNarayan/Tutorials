/*
 * RetryWithBackoff Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Retry failed operations with increasing delays to avoid overwhelming systems.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    for i := 1; i <= 3; i++ {
        if i < 3 { fmt.Printf("[Retry] attempt %d failed, wait\n", i) } else { fmt.Printf("[Retry] success on attempt %d\n", i) }
    }
}

func main() {
	fmt.Println("=== RetryWithBackoff Demo ===")
	run()
	fmt.Println("=== Done ===")
}
