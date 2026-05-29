/*
 * Go Idiom: Embedding Over Inheritance
 * Compose behavior via struct embedding instead of class hierarchies.
 */
package main

import "fmt"

type Logger struct{}

func (Logger) Log(msg string) { fmt.Println("[log]", msg) }

type Server struct {
	Logger
	name string
}

func (s *Server) Start() {
	s.Log("starting " + s.name)
	fmt.Println("Server", s.name, "is running")
}

func main() {
	fmt.Println("=== Embedding Over Inheritance ===")
	s := &Server{name: "api", Logger: Logger{}}
	s.Start()
	fmt.Println("=== Done ===")
}
