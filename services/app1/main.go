package main

import (
	"fmt"

	"example.com/mathlib"
)

func main() {
	a, b := 5, 3

	sum := mathlib.Add(a, b)
	product := mathlib.Multiply(a, b)

	fmt.Println("=== App1: Basic Math Operations ===")
	fmt.Printf("%d + %d = %d\n", a, b, sum)
	fmt.Printf("%d × %d = %d\n", a, b, product)
}
