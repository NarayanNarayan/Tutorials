// InterfaceDesign demonstrates idiomatic interface design in Go.
package main

import (
	"fmt"
	"io"
	"strings"
)

func main() {
	fmt.Println("=== Interface Design ===\n")
	demonstrateSmallInterfaces()
	demonstrateAcceptInterfaces()
}

func demonstrateSmallInterfaces() {
	fmt.Println("--- Small Interfaces ---")
	fmt.Println("io.Reader and io.Writer are minimal, composable interfaces")
	var r io.Reader = strings.NewReader("hello")
	buf := make([]byte, 5)
	n, _ := r.Read(buf)
	fmt.Printf("read %d bytes: %q\n", n, buf)
	fmt.Println()
}

func demonstrateAcceptInterfaces() {
	fmt.Println("--- Accept Interfaces, Return Structs ---")
	greeter := NewGreeter("World")
	fmt.Println(greet(greeter))
	fmt.Println()
}

type Greeter struct {
	target string
}

func NewGreeter(target string) Greeter {
	return Greeter{target: target}
}

func (g Greeter) Greet() string {
	return "Hello, " + g.target + "!"
}

func greet(s fmt.Stringer) string {
	return s.String()
}

func (g Greeter) String() string {
	return g.Greet()
}
