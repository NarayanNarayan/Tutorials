// Context demonstrates context for cancellation, timeouts, and values.
package main

import (
	"context"
	"fmt"
	"time"
)

func main() {
	fmt.Println("=== Context ===\n")
	demonstrateCancel()
	demonstrateTimeout()
	demonstrateValues()
}

func demonstrateCancel() {
	fmt.Println("--- Cancel ---")
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()

	go doWork(ctx)

	time.Sleep(50 * time.Millisecond)
	cancel()
	time.Sleep(20 * time.Millisecond)
	fmt.Println()
}

func demonstrateTimeout() {
	fmt.Println("--- Timeout ---")
	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Millisecond)
	defer cancel()

	select {
	case <-time.After(100 * time.Millisecond):
		fmt.Println("work finished")
	case <-ctx.Done():
		fmt.Println("timeout:", ctx.Err())
	}
	fmt.Println()
}

func demonstrateValues() {
	fmt.Println("--- Context Values ---")
	type key string
	ctx := context.WithValue(context.Background(), key("requestID"), "abc-123")
	fmt.Println("requestID:", ctx.Value(key("requestID")))
	fmt.Println()
}

func doWork(ctx context.Context) {
	for {
		select {
		case <-ctx.Done():
			fmt.Println("work cancelled:", ctx.Err())
			return
		default:
			time.Sleep(10 * time.Millisecond)
		}
	}
}
