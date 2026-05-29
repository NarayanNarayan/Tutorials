/*
 * SecureProxy Pattern (10-security)
 * Theme: Auth, claims, and secrets
 * Control access to sensitive operations through an authorization-checking proxy.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    read := func(token string) string {
        if token != "valid" { fmt.Println("[SecureProxy] denied"); return "" }
        fmt.Println("[SecureProxy] authorized"); return "secret-content"
    }
    fmt.Println(read("bad"))
    fmt.Println(read("valid"))
}

func main() {
	fmt.Println("=== SecureProxy Demo ===")
	run()
	fmt.Println("=== Done ===")
}
