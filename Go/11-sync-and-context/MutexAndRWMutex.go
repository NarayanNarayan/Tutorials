// MutexAndRWMutex demonstrates sync.Mutex and sync.RWMutex.
package main

import (
	"fmt"
	"sync"
)

type SafeCounter struct {
	mu    sync.RWMutex
	value int
}

func (c *SafeCounter) Inc() {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.value++
}

func (c *SafeCounter) Value() int {
	c.mu.RLock()
	defer c.mu.RUnlock()
	return c.value
}

func main() {
	fmt.Println("=== Mutex and RWMutex ===\n")
	c := SafeCounter{}
	var wg sync.WaitGroup

	for i := 0; i < 100; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			c.Inc()
		}()
	}
	wg.Wait()
	fmt.Println("final count:", c.Value())
}
