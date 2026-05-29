// CGOOverview documents CGO without requiring a C compiler for this demo.
//
// CGO enables Go to call C code:
//
//   /*
//   #include <stdio.h>
//   */
//   import "C"
//
// Build requirements:
// - C compiler (gcc/clang) must be installed
// - Cross-compilation is limited when CGO_ENABLED=1
// - Slower builds; complicates deployment
//
// Disable CGO for static binaries: CGO_ENABLED=0 go build
package main

import "fmt"

func main() {
	fmt.Println("=== CGO Overview ===\n")
	fmt.Println("CGO imports C code into Go via special import \"C\"")
	fmt.Println("Use only when necessary (existing C libs, OS APIs)")
	fmt.Println("Prefer pure Go or syscall package when possible")
	fmt.Println()
	fmt.Println("Set CGO_ENABLED=0 for fully static Go binaries")
}
