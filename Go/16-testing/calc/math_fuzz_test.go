package calc

import "testing"

func FuzzAdd(f *testing.F) {
	f.Add(2, 3)
	f.Fuzz(func(t *testing.T, a, b int) {
		got := Add(a, b)
		if got != a+b {
			t.Errorf("Add(%d, %d) = %d; want %d", a, b, got, a+b)
		}
	})
}
