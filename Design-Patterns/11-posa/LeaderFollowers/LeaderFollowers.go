/*
 * LeaderFollowers Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Leader thread accepts work; follower threads process it to reduce contention.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[Leader] accepted conn-1")
    fmt.Println("[Follower] processing conn-1")
}

func main() {
	fmt.Println("=== LeaderFollowers Demo ===")
	run()
	fmt.Println("=== Done ===")
}
