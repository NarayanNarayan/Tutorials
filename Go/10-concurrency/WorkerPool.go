// WorkerPool demonstrates a fixed-size worker pool pattern.
package main

import (
	"fmt"
	"sync"
)

func main() {
	fmt.Println("=== Worker Pool ===\n")
	jobs := make(chan int, 10)
	results := make(chan int, 10)

	var wg sync.WaitGroup
	numWorkers := 3

	for w := 1; w <= numWorkers; w++ {
		wg.Add(1)
		go worker(w, jobs, results, &wg)
	}

	for j := 1; j <= 5; j++ {
		jobs <- j
	}
	close(jobs)
	wg.Wait()
	close(results)

	for r := range results {
		fmt.Println("result:", r)
	}
}

func worker(id int, jobs <-chan int, results chan<- int, wg *sync.WaitGroup) {
	defer wg.Done()
	for j := range jobs {
		fmt.Printf("worker %d processing job %d\n", id, j)
		results <- j * j
	}
}
