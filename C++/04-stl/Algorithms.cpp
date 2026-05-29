/**
 * Demonstrates STL Algorithms in C++
 *
 * Topics:
 * - Non-modifying: find, count, all_of
 * - Modifying: transform, fill, generate
 * - Sorting and binary search
 * - Ranges algorithms (C++20)
 */

#include <algorithm>
#include <iostream>
#include <numeric>
#include <ranges>
#include <vector>

static void demonstrateNonModifying() {
    std::cout << "--- Non-Modifying Algorithms ---\n";

    std::vector<int> nums = {1, 2, 3, 4, 5, 3, 2};

    auto it = std::find(nums.begin(), nums.end(), 3);
    std::cout << "find(3): " << (it != nums.end() ? "found" : "not found") << '\n';

    int count = std::count(nums.begin(), nums.end(), 3);
    std::cout << "count(3): " << count << '\n';

    bool allPositive = std::all_of(nums.begin(), nums.end(), [](int n) { return n > 0; });
    std::cout << "all positive: " << allPositive << '\n';
}

static void demonstrateModifying() {
    std::cout << "\n--- Modifying Algorithms ---\n";

    std::vector<int> nums = {1, 2, 3, 4, 5};
    std::transform(nums.begin(), nums.end(), nums.begin(), [](int n) { return n * 2; });

    std::cout << "After transform (*2): ";
    for (int n : nums) std::cout << n << ' ';
    std::cout << '\n';

    std::fill(nums.begin() + 2, nums.end(), 0);
    std::cout << "After fill from index 2: ";
    for (int n : nums) std::cout << n << ' ';
    std::cout << '\n';
}

static void demonstrateSorting() {
    std::cout << "\n--- Sorting and Binary Search ---\n";

    std::vector<int> nums = {5, 2, 8, 1, 9, 3};
    std::sort(nums.begin(), nums.end());

    std::cout << "Sorted: ";
    for (int n : nums) std::cout << n << ' ';
    std::cout << '\n';

    bool found = std::binary_search(nums.begin(), nums.end(), 5);
    std::cout << "binary_search(5): " << found << '\n';
}

static void demonstrateNumeric() {
    std::cout << "\n--- Numeric Algorithms ---\n";

    std::vector<int> nums = {1, 2, 3, 4, 5};
    int sum = std::accumulate(nums.begin(), nums.end(), 0);
    int product = std::reduce(nums.begin(), nums.end(), 1, std::multiplies{});

    std::cout << "Sum: " << sum << ", Product: " << product << '\n';
}

static void demonstrateRangesAlgorithms() {
    std::cout << "\n--- Ranges Algorithms (C++20) ---\n";

    std::vector<int> nums = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};

    auto even = nums
        | std::views::filter([](int n) { return n % 2 == 0; })
        | std::views::transform([](int n) { return n * n; });

    std::cout << "Even squares: ";
    for (int v : even) std::cout << v << ' ';
    std::cout << '\n';

    auto sorted = nums | std::views::take(5);
    std::cout << "First 5: ";
    for (int v : sorted) std::cout << v << ' ';
    std::cout << '\n';
}

int main() {
    std::cout << "=== Algorithms ===\n\n";
    demonstrateNonModifying();
    demonstrateModifying();
    demonstrateSorting();
    demonstrateNumeric();
    demonstrateRangesAlgorithms();
    return 0;
}
