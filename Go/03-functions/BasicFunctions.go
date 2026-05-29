// BasicFunctions demonstrates function syntax, multiple returns, and named returns.
package main

import "fmt"

func main() {
	fmt.Println("=== Basic Functions ===\n")
	demonstrateSimpleFunctions()
	demonstrateMultipleReturns()
	demonstrateNamedReturns()
}

func demonstrateSimpleFunctions() {
	fmt.Println("--- Simple Functions ---")
	fmt.Println("add(3, 4) =", add(3, 4))
	fmt.Println("greet(\"Go\") =", greet("Go"))
	fmt.Println()
}

func demonstrateMultipleReturns() {
	fmt.Println("--- Multiple Return Values ---")
	sum, product := calculate(3, 4)
	fmt.Printf("sum=%d product=%d\n", sum, product)

	q, r := divide(10, 3)
	fmt.Printf("quotient=%d remainder=%d\n", q, r)
	fmt.Println()
}

func demonstrateNamedReturns() {
	fmt.Println("--- Named Return Values ---")
	area, perimeter := rectangleStats(5, 3)
	fmt.Printf("area=%.1f perimeter=%.1f\n", area, perimeter)
	fmt.Println()
}

func add(a, b int) int {
	return a + b
}

func greet(name string) string {
	return "Hello, " + name + "!"
}

func calculate(a, b int) (int, int) {
	return a + b, a * b
}

func divide(a, b int) (int, int) {
	return a / b, a % b
}

func rectangleStats(width, height float64) (area, perimeter float64) {
	area = width * height
	perimeter = 2 * (width + height)
	return // naked return uses named values
}
