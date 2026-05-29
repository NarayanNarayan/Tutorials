/*
 * Go Idiom: Functional Options
 * Configure structs with optional functions instead of large constructors.
 */
package main

import "fmt"

type Server struct {
	host string
	port int
}

type Option func(*Server)

func WithHost(host string) Option {
	return func(s *Server) { s.host = host }
}

func WithPort(port int) Option {
	return func(s *Server) { s.port = port }
}

func NewServer(opts ...Option) *Server {
	s := &Server{host: "localhost", port: 8080}
	for _, opt := range opts {
		opt(s)
	}
	return s
}

func main() {
	fmt.Println("=== Functional Options Demo ===")
	defaultSrv := NewServer()
	customSrv := NewServer(WithHost("api.example.com"), WithPort(443))
	fmt.Printf("Default: %s:%d\n", defaultSrv.host, defaultSrv.port)
	fmt.Printf("Custom:  %s:%d\n", customSrv.host, customSrv.port)
	fmt.Println("=== Done ===")
}
