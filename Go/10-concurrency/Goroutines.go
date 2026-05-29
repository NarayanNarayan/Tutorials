// Goroutines demonstrates lightweight concurrent execution.
package main

import (
	"fmt"
	"sync"
	"time"
)

func main() {
	fmt.Println("=== Goroutines ===\n")
	demonstrateBasicGoroutine()
	demonstrateWaitWithWaitGroup()
}

func demonstrateBasicGoroutine() {
	fmt.Println("--- Basic Goroutine ---")
	go func() {
		fmt.Println("goroutine: hello from background")
	}()
	time.Sleep(100 * time.Millisecond)
	fmt.Println("main: done waiting")
	fmt.Println()
}

func demonstrateWaitWithWaitGroup() {
	fmt.Println("--- Goroutines with WaitGroup ---")
	var wg sync.WaitGroup
	for i := 1; i <= 3; i++ {
		wg.Add(1)
		go func(n int) {
			defer wg.Done()
			fmt.Printf("worker %d done\n", n)
		}(i)
	}
	wg.Wait()
	fmt.Println("all workers finished")
	fmt.Println()
}
