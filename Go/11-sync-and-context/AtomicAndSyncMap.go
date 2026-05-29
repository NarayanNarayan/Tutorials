// AtomicAndSyncMap demonstrates sync/atomic and sync.Map.
package main

import (
	"fmt"
	"sync"
	"sync/atomic"
)

func main() {
	fmt.Println("=== Atomic and sync.Map ===\n")
	demonstrateAtomic()
	demonstrateSyncMap()
}

func demonstrateAtomic() {
	fmt.Println("--- atomic ---")
	var counter int64
	var wg sync.WaitGroup
	for i := 0; i < 100; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			atomic.AddInt64(&counter, 1)
		}()
	}
	wg.Wait()
	fmt.Println("atomic counter:", atomic.LoadInt64(&counter))
	fmt.Println()
}

func demonstrateSyncMap() {
	fmt.Println("--- sync.Map ---")
	var m sync.Map
	m.Store("key", 42)
	if v, ok := m.Load("key"); ok {
		fmt.Println("loaded:", v)
	}
	m.Delete("key")
	fmt.Println()
}
