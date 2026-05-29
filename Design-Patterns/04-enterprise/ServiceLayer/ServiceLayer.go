/*
 * ServiceLayer Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Define an application's boundary and set of available operations as a layer of services.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    type Order struct{ ID int; Items []float64 }
    total := func(o Order) float64 { s:=0.0; for _,x:=range o.Items { s+=x }; return s }
    fmt.Println("[ServiceLayer] place 10 total=", total(Order{10, []float64{9.5, 4.0}}))
    fmt.Println("[Repo] saved order 10")
}

func main() {
	fmt.Println("=== ServiceLayer Demo ===")
	run()
	fmt.Println("=== Done ===")
}
