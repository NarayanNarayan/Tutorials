// BufferedChannels demonstrates channels with capacity.
package main

import "fmt"

func main() {
	fmt.Println("=== Buffered Channels ===\n")
	demonstrateBuffered()
	demonstrateBlocking()
}

func demonstrateBuffered() {
	fmt.Println("--- Buffered Channel ---")
	ch := make(chan int, 3)
	ch <- 1
	ch <- 2
	ch <- 3
	fmt.Println(<-ch, <-ch, <-ch)
	fmt.Println()
}

func demonstrateBlocking() {
	fmt.Println("--- Blocking Behavior ---")
	ch := make(chan int, 1)
	ch <- 1
	fmt.Println("sent 1 without blocking (buffer has capacity)")
	fmt.Println("second send would block until receive:")
	fmt.Println("received:", <-ch)
	fmt.Println()
}
