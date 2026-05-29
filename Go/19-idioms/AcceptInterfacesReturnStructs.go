/*
 * Go Idiom: Accept Interfaces, Return Structs
 * Functions accept minimal interfaces; return concrete types.
 */
package main

import (
	"fmt"
	"strings"
)

type Reader interface {
	Read() string
}

type StringReader struct {
	data string
}

func (s StringReader) Read() string { return s.data }

type Result struct {
	Upper string
	Len   int
}

func Process(r Reader) Result {
	text := r.Read()
	return Result{Upper: strings.ToUpper(text), Len: len(text)}
}

func main() {
	fmt.Println("=== Accept Interfaces, Return Structs ===")
	result := Process(StringReader{data: "hello go"})
	fmt.Printf("Upper=%s Len=%d\n", result.Upper, result.Len)
	fmt.Println("=== Done ===")
}
