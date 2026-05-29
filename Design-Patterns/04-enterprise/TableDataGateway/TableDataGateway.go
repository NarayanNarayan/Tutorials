/*
 * TableDataGateway Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * An object that acts as a Gateway to a database table, holding CRUD SQL.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    rows := map[int]string{}
    rows[1] = "Ada"; fmt.Println("[Gateway] INSERT 1")
    fmt.Println("[Gateway] SELECT 1 ->", rows[1])
    delete(rows, 1); fmt.Println("[Gateway] DELETE 1")
}

func main() {
	fmt.Println("=== TableDataGateway Demo ===")
	run()
	fmt.Println("=== Done ===")
}
