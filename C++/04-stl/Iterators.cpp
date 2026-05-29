/**
 * Demonstrates Iterators in C++
 *
 * Topics:
 * - Iterator categories
 * - begin/end, rbegin/rend
 * - Iterator operations and adaptors
 * - Iterator invalidation
 */

#include <iostream>
#include <iterator>
#include <list>
#include <vector>

static void demonstrateBasicIterators() {
    std::cout << "--- Basic Iterators ---\n";

    std::vector<int> nums = {10, 20, 30, 40, 50};

    std::cout << "Forward: ";
    for (auto it = nums.begin(); it != nums.end(); ++it) {
        std::cout << *it << ' ';
    }
    std::cout << '\n';

    std::cout << "Reverse: ";
    for (auto it = nums.rbegin(); it != nums.rend(); ++it) {
        std::cout << *it << ' ';
    }
    std::cout << '\n';

    std::cout << "Range-for (preferred): ";
    for (const auto& n : nums) std::cout << n << ' ';
    std::cout << '\n';
}

static void demonstrateIteratorOperations() {
    std::cout << "\n--- Iterator Operations ---\n";

    std::vector<int> nums = {1, 2, 3, 4, 5};
    auto it = nums.begin();
    std::advance(it, 2);
    std::cout << "After advance(2): " << *it << '\n';

    auto dist = std::distance(nums.begin(), nums.end());
    std::cout << "Distance: " << dist << '\n';

    std::vector<int> dest(3);
    std::copy(nums.begin(), nums.begin() + 3, dest.begin());
    std::cout << "Copied first 3: ";
    for (int v : dest) std::cout << v << ' ';
    std::cout << '\n';
}

static void demonstrateInsertIterator() {
    std::cout << "\n--- Insert Iterators ---\n";

    std::vector<int> src = {1, 2, 3};
    std::list<int> dst;

    std::copy(src.begin(), src.end(), std::back_inserter(dst));
    std::cout << "Copied to list via back_inserter: ";
    for (int v : dst) std::cout << v << ' ';
    std::cout << '\n';
}

static void demonstrateConstIterator() {
    std::cout << "\n--- const_iterator ---\n";

    const std::vector<int> nums = {1, 2, 3};
    for (auto it = nums.cbegin(); it != nums.cend(); ++it) {
        std::cout << *it << ' ';
        // *it = 0;  // ERROR: const
    }
    std::cout << '\n';
}

static void demonstrateInvalidation() {
    std::cout << "\n--- Iterator Invalidation ---\n";
    std::cout << "vector: insert/erase may invalidate all iterators\n";
    std::cout << "list:   insert/erase does NOT invalidate other iterators\n";
    std::cout << "map/set: erase only invalidates erased element's iterator\n";
}

int main() {
    std::cout << "=== Iterators ===\n\n";
    demonstrateBasicIterators();
    demonstrateIteratorOperations();
    demonstrateInsertIterator();
    demonstrateConstIterator();
    demonstrateInvalidation();
    return 0;
}
