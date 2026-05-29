// Channels demonstrates unbuffered channel synchronization.
package main

import "fmt"

func main() {
	fmt.Println("=== Channels ===\n")
	demonstrateUnbufferedChannel()
	demonstrateChannelDirection()
}

func demonstrateUnbufferedChannel() {
	fmt.Println("--- Unbuffered Channel ---")
	ch := make(chan string)

	go func() {
		ch <- "message from goroutine"
	}()

	msg := <-ch
	fmt.Println("received:", msg)
	fmt.Println()
}

func demonstrateChannelDirection() {
	fmt.Println("--- Channel Directions ---")
	ch := make(chan int, 1)
	sendOnly(ch)
	v := receiveOnly(ch)
	fmt.Println("value:", v)
	fmt.Println()
}

func sendOnly(ch chan<- int) {
	ch <- 42
}

func receiveOnly(ch <-chan int) int {
	return <-ch
}
