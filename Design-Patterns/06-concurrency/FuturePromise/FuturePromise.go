/*
 * FuturePromise Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Represent a result that will be available asynchronously.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    ch := make(chan string, 1)
    go func() { fmt.Println("[Async] computed"); ch <- "data" }()
    v := <-ch
    fmt.Println("[Promise] resolved:", v)
}

func main() {
	fmt.Println("=== FuturePromise Demo ===")
	run()
	fmt.Println("=== Done ===")
}
