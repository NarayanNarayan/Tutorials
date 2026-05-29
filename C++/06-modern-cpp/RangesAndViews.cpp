/**
 * Demonstrates Ranges and Views in C++20/23
 */

#include <algorithm>
#include <iostream>
#include <ranges>
#include <vector>

static void demonstrateViews() {
    std::cout << "--- Range Views ---\n";

    std::vector<int> nums = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};

    auto evens = nums
        | std::views::filter([](int n) { return n % 2 == 0; })
        | std::views::transform([](int n) { return n * n; });

    std::cout << "Even squares: ";
    for (int v : evens) std::cout << v << ' ';
    std::cout << '\n';
}

static void demonstrateTakeDrop() {
    std::cout << "\n--- take / drop ---\n";

    std::vector<int> nums = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};

    auto first3 = nums | std::views::take(3);
    auto skip5 = nums | std::views::drop(5);

    std::cout << "First 3: ";
    for (int v : first3) std::cout << v << ' ';
    std::cout << "\nSkip 5: ";
    for (int v : skip5) std::cout << v << ' ';
    std::cout << '\n';
}

static void demonstrateReverseAndZip() {
    std::cout << "\n--- reverse / iota ---\n";

    auto reversed = std::views::iota(1, 6) | std::views::reverse;
    std::cout << "Reversed 1-5: ";
    for (int v : reversed) std::cout << v << ' ';
    std::cout << '\n';
}

static void demonstrateRangesAlgorithms() {
    std::cout << "\n--- Ranges Algorithms ---\n";

    std::vector<int> nums = {5, 2, 8, 1, 9, 3};
    std::ranges::sort(nums);

    std::cout << "Sorted: ";
    for (int v : nums) std::cout << v << ' ';
    std::cout << '\n';

    bool hasEven = std::ranges::any_of(nums, [](int n) { return n % 2 == 0; });
    std::cout << "Has even: " << hasEven << '\n';
}

static void demonstrateRangesTo() {
    std::cout << "\n--- ranges::to (C++23) ---\n";

    auto vec = std::views::iota(1, 6)
        | std::views::transform([](int n) { return n * 2; })
        | std::ranges::to<std::vector>();

    std::cout << "Materialized vector: ";
    for (int v : vec) std::cout << v << ' ';
    std::cout << '\n';
}

static void demonstrateLazyEvaluation() {
    std::cout << "\n--- Lazy Evaluation ---\n";
    std::cout << "Views compose without intermediate containers\n";
    std::cout << "Evaluation happens on iteration (pull-based)\n";
}

int main() {
    std::cout << "=== Ranges and Views ===\n\n";
    demonstrateViews();
    demonstrateTakeDrop();
    demonstrateReverseAndZip();
    demonstrateRangesAlgorithms();
    demonstrateRangesTo();
    demonstrateLazyEvaluation();
    return 0;
}
