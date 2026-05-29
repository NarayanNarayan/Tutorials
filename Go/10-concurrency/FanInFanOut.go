// FanInFanOut demonstrates fan-out (multiple workers) and fan-in (merge).
package main

import (
	"fmt"
	"sync"
)

func main() {
	fmt.Println("=== Fan-In / Fan-Out ===\n")

	jobs := make(chan int, 5)
	for i := 1; i <= 5; i++ {
		jobs <- i
	}
	close(jobs)

	// Fan-out: two workers process jobs
	w1 := worker(jobs)
	w2 := worker(jobs)

	// Fan-in: merge worker outputs
	for v := range fanIn(w1, w2) {
		fmt.Println("merged:", v)
	}
}

func worker(in <-chan int) <-chan int {
	out := make(chan int)
	go func() {
		for v := range in {
			out <- v * 10
		}
		close(out)
	}()
	return out
}

func fanIn(channels ...<-chan int) <-chan int {
	out := make(chan int)
	var wg sync.WaitGroup
	wg.Add(len(channels))

	for _, ch := range channels {
		go func(c <-chan int) {
			defer wg.Done()
			for v := range c {
				out <- v
			}
		}(ch)
	}

	go func() {
		wg.Wait()
		close(out)
	}()

	return out
}
