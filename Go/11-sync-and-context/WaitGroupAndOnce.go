// WaitGroupAndOnce demonstrates sync.WaitGroup and sync.Once.
package main

import (
	"fmt"
	"sync"
)

func main() {
	fmt.Println("=== WaitGroup and Once ===\n")
	demonstrateWaitGroup()
	demonstrateOnce()
}

func demonstrateWaitGroup() {
	fmt.Println("--- WaitGroup ---")
	var wg sync.WaitGroup
	for i := 1; i <= 3; i++ {
		wg.Add(1)
		go func(n int) {
			defer wg.Done()
			fmt.Printf("task %d complete\n", n)
		}(i)
	}
	wg.Wait()
	fmt.Println("all tasks done\n")
}

func demonstrateOnce() {
	fmt.Println("--- sync.Once ---")
	var once sync.Once
	init := func() { fmt.Println("initialized exactly once") }
	for i := 0; i < 3; i++ {
		once.Do(init)
	}
	fmt.Println()
}
