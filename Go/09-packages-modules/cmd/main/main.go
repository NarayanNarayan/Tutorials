// Multi-package example: imports greeter from the same module.
package main

import (
	"fmt"

	"tutorials/go/09-packages-modules/greeter"
)

func main() {
	fmt.Println(greeter.Greet("Go Developer"))
}
