// Profiling demonstrates basic CPU profiling with pprof.
package main

import (
	"fmt"
	"os"
	"runtime/pprof"
)

func main() {
	fmt.Println("=== Profiling ===\n")

	f, err := os.Create("cpu.prof")
	if err != nil {
		panic(err)
	}
	defer f.Close()
	defer os.Remove("cpu.prof")

	if err := pprof.StartCPUProfile(f); err != nil {
		panic(err)
	}
	defer pprof.StopCPUProfile()

	work()
	fmt.Println("CPU profile written to cpu.prof (removed after demo)")
	fmt.Println("Analyze with: go tool pprof cpu.prof")
}

func work() {
	total := 0
	for i := 0; i < 1_000_000; i++ {
		total += i
	}
	fmt.Println("work result:", total)
}
