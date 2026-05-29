// BuildTags demonstrates build constraints.
//
// Build with tags:
//
//	go run -tags debug BuildTags.go
//	go run BuildTags.go
package main

import "fmt"

// Additional files can use:
//   //go:build debug
//   // +build debug

func main() {
	fmt.Println("=== Build Tags ===\n")
	fmt.Println("Default build (no tags)")
	printBuildInfo()
}

func printBuildInfo() {
	fmt.Println("Use //go:build tags to compile different files for debug/release")
	fmt.Println("Example: //go:build linux && amd64")
}
