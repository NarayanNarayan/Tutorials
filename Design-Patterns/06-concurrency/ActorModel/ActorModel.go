/*
 * ActorModel Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Encapsulate state behind actors that communicate only via asynchronous messages.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    mailbox := []string{"increment", "get"}
    fmt.Println("[Counter] received", mailbox[0])
    fmt.Println("[Counter] received", mailbox[1])
}

func main() {
	fmt.Println("=== ActorModel Demo ===")
	run()
	fmt.Println("=== Done ===")
}
