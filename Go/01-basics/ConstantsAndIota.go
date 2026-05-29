// ConstantsAndIota demonstrates constants and iota enumerations.
//
// const: compile-time constants
// iota: auto-incrementing counter in const blocks
package main

import "fmt"

const Pi = 3.14159
const Greeting = "Hello"

const (
	StatusOK    = 200
	StatusNotFound = 404
)

const (
	_  = iota // skip 0
	KB = 1 << (10 * iota)
	MB
	GB
)

const (
	Sunday = iota
	Monday
	Tuesday
	Wednesday
	Thursday
	Friday
	Saturday
)

func main() {
	fmt.Println("=== Constants and Iota ===\n")

	demonstrateConstants()
	demonstrateIotaSizes()
	demonstrateIotaDays()
}

func demonstrateConstants() {
	fmt.Println("--- Constants ---")
	fmt.Println("Pi:", Pi)
	fmt.Println("Greeting:", Greeting)
	fmt.Printf("HTTP OK: %d, Not Found: %d\n", StatusOK, StatusNotFound)
	fmt.Println()
}

func demonstrateIotaSizes() {
	fmt.Println("--- Iota: Size Constants ---")
	fmt.Printf("KB=%d MB=%d GB=%d\n", KB, MB, GB)
	fmt.Println()
}

func demonstrateIotaDays() {
	fmt.Println("--- Iota: Days of Week ---")
	days := []string{"Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"}
	for i := Sunday; i <= Saturday; i++ {
		fmt.Printf("%d = %s\n", i, days[i])
	}
	fmt.Println()
}
