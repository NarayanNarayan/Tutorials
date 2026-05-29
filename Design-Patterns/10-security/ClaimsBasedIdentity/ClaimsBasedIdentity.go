/*
 * ClaimsBasedIdentity Pattern (10-security)
 * Theme: Auth, claims, and secrets
 * Represent identity and permissions as a set of claims rather than roles only.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    claims := map[string]string{"sub": "user-1", "role": "admin"}
    fmt.Printf("[Claims] sub=%s admin=%v\n", claims["sub"], claims["role"] == "admin")
}

func main() {
	fmt.Println("=== ClaimsBasedIdentity Demo ===")
	run()
	fmt.Println("=== Done ===")
}
