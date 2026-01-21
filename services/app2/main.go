package main

import (
	"fmt"

	"example.com/mathlib"
)

func main() {
	numbers := []int{1, 2, 3, 4, 5}

	fmt.Println("=== App2: Batch Calculations ===")
	fmt.Printf("Numbers: %v\n", numbers)

	// Calculate sum
	total := 0
	for _, n := range numbers {
		total = mathlib.Add(total, n)
	}
	fmt.Printf("Sum: %d\n", total)

	// Calculate product
	product := 1
	for _, n := range numbers {
		product = mathlib.Multiply(product, n)
	}
	fmt.Printf("Product: %d\n", product)
}
