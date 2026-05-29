// Middleware demonstrates HTTP middleware chaining.
package main

import (
	"fmt"
	"net/http"
	"net/http/httptest"
	"strings"
)

func main() {
	fmt.Println("=== Middleware ===\n")

	handler := chain(
		loggingMiddleware,
		authMiddleware,
	)(finalHandler)

	server := httptest.NewServer(handler)
	defer server.Close()

	resp, _ := http.Get(server.URL)
	fmt.Println("Response without auth header:")
	fmt.Println(strings.TrimSpace(readBody(resp)))

	req, _ := http.NewRequest(http.MethodGet, server.URL, nil)
	req.Header.Set("Authorization", "secret-token")
	resp2, _ := http.DefaultClient.Do(req)
	fmt.Println("\nResponse with auth header:")
	fmt.Println(strings.TrimSpace(readBody(resp2)))
}

func readBody(resp *http.Response) string {
	defer resp.Body.Close()
	buf := make([]byte, 256)
	n, _ := resp.Body.Read(buf)
	return string(buf[:n])
}

type Middleware func(http.Handler) http.Handler

func chain(middlewares ...Middleware) Middleware {
	return func(final http.Handler) http.Handler {
		for i := len(middlewares) - 1; i >= 0; i-- {
			final = middlewares[i](final)
		}
		return final
	}
}

func loggingMiddleware(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		fmt.Println("  [log]", r.Method, r.URL.Path)
		next.ServeHTTP(w, r)
	})
}

func authMiddleware(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Header.Get("Authorization") != "secret-token" {
			http.Error(w, "unauthorized", http.StatusUnauthorized)
			return
		}
		next.ServeHTTP(w, r)
	})
}

func finalHandler(w http.ResponseWriter, r *http.Request) {
	fmt.Fprint(w, "Hello, authenticated user!")
}
