// Maps demonstrates map creation, access, iteration, and deletion.
package main

import "fmt"

func main() {
	fmt.Println("=== Maps ===\n")
	demonstrateMapBasics()
	demonstrateMapExistence()
	demonstrateMapIteration()
}

func demonstrateMapBasics() {
	fmt.Println("--- Map Basics ---")
	ages := map[string]int{
		"Alice": 30,
		"Bob":   25,
	}
	ages["Charlie"] = 35
	fmt.Println("ages:", ages)
	delete(ages, "Bob")
	fmt.Println("after delete Bob:", ages)
	fmt.Println()
}

func demonstrateMapExistence() {
	fmt.Println("--- Existence Check ---")
	scores := map[string]int{"math": 90}
	if v, ok := scores["math"]; ok {
		fmt.Println("math score:", v)
	}
	if _, ok := scores["history"]; !ok {
		fmt.Println("history: not found")
	}
	fmt.Println()
}

func demonstrateMapIteration() {
	fmt.Println("--- Map Iteration ---")
	colors := map[string]string{"red": "#FF0000", "green": "#00FF00"}
	for k, v := range colors {
		fmt.Printf("%s -> %s\n", k, v)
	}
	fmt.Println()
}
