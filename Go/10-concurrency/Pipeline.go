// Pipeline demonstrates stage-based data processing pipelines.
package main

import "fmt"

func main() {
	fmt.Println("=== Pipeline ===\n")

	nums := generate(1, 2, 3, 4, 5)
	squared := square(nums)
	doubled := double(squared)

	for v := range doubled {
		fmt.Println("output:", v)
	}
}

func generate(nums ...int) <-chan int {
	out := make(chan int)
	go func() {
		for _, n := range nums {
			out <- n
		}
		close(out)
	}()
	return out
}

func square(in <-chan int) <-chan int {
	out := make(chan int)
	go func() {
		for n := range in {
			out <- n * n
		}
		close(out)
	}()
	return out
}

func double(in <-chan int) <-chan int {
	out := make(chan int)
	go func() {
		for n := range in {
			out <- n * 2
		}
		close(out)
	}()
	return out
}
