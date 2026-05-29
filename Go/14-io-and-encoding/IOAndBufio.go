// IOAndBufio demonstrates io.Reader, io.Writer, and bufio.Scanner.
package main

import (
	"bufio"
	"fmt"
	"strings"
)

func main() {
	fmt.Println("=== I/O and Bufio ===\n")
	demonstrateStringsReader()
	demonstrateScanner()
}

func demonstrateStringsReader() {
	fmt.Println("--- strings.Reader ---")
	r := strings.NewReader("Hello, Go!")
	buf := make([]byte, 5)
	n, _ := r.Read(buf)
	fmt.Printf("read %d bytes: %q\n", n, buf)
	fmt.Println()
}

func demonstrateScanner() {
	fmt.Println("--- bufio.Scanner ---")
	input := "line1\nline2\nline3\n"
	scanner := bufio.NewScanner(strings.NewReader(input))
	for scanner.Scan() {
		fmt.Println("line:", scanner.Text())
	}
	fmt.Println()
}
