// CondAndPool demonstrates sync.Cond and sync.Pool.
package main

import (
	"fmt"
	"sync"
)

func main() {
	fmt.Println("=== Cond and Pool ===\n")
	demonstratePool()
	demonstrateCond()
}

func demonstratePool() {
	fmt.Println("--- sync.Pool ---")
	pool := sync.Pool{
		New: func() any {
			return make([]byte, 1024)
		},
	}
	buf := pool.Get().([]byte)
	fmt.Println("got buffer len:", len(buf))
	pool.Put(buf)
	fmt.Println("returned buffer to pool")
	fmt.Println()
}

func demonstrateCond() {
	fmt.Println("--- sync.Cond ---")
	var mu sync.Mutex
	cond := sync.NewCond(&mu)
	ready := false

	go func() {
		mu.Lock()
		for !ready {
			cond.Wait()
		}
		fmt.Println("goroutine: ready!")
		mu.Unlock()
	}()

	mu.Lock()
	ready = true
	cond.Signal()
	mu.Unlock()
	fmt.Println()
}
