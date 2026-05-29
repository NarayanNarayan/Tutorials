// Select demonstrates multiplexing channel operations.
package main

import (
	"fmt"
	"time"
)

func main() {
	fmt.Println("=== Select ===\n")
	demonstrateSelect()
	demonstrateSelectDefault()
	demonstrateSelectTimeout()
}

func demonstrateSelect() {
	fmt.Println("--- Select ---")
	ch1 := make(chan string)
	ch2 := make(chan string)

	go func() { ch1 <- "from ch1" }()
	go func() { ch2 <- "from ch2" }()

	for i := 0; i < 2; i++ {
		select {
		case msg := <-ch1:
			fmt.Println(msg)
		case msg := <-ch2:
			fmt.Println(msg)
		}
	}
	fmt.Println()
}

func demonstrateSelectDefault() {
	fmt.Println("--- Select with default ---")
	ch := make(chan int)
	select {
	case v := <-ch:
		fmt.Println("received:", v)
	default:
		fmt.Println("no message ready")
	}
	fmt.Println()
}

func demonstrateSelectTimeout() {
	fmt.Println("--- Select Timeout ---")
	ch := make(chan string)
	select {
	case msg := <-ch:
		fmt.Println(msg)
	case <-time.After(50 * time.Millisecond):
		fmt.Println("timeout: no message received")
	}
	fmt.Println()
}
