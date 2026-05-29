/**
 * Demonstrates Dynamic Memory in C++
 *
 * Topics:
 * - new and delete operators
 * - new[] and delete[] for arrays
 * - Memory leaks and how to avoid them
 * - Placement new (brief)
 * - Prefer smart pointers / containers
 */

#include <cstdio>
#include <iostream>
#include <memory>
#include <string>
#include <vector>

static void demonstrateSingleObject() {
    std::cout << "--- Single Object Allocation ---\n";

    int* p = new int{42};
    std::cout << "*p = " << *p << '\n';
    delete p;
    p = nullptr;

    auto* str = new std::string{"Hello, heap!"};
    std::cout << *str << '\n';
    delete str;
}

static void demonstrateArrayAllocation() {
    std::cout << "\n--- Array Allocation ---\n";

    int* arr = new int[5]{1, 2, 3, 4, 5};
    for (int i = 0; i < 5; ++i) {
        std::cout << arr[i] << ' ';
    }
    std::cout << '\n';
    delete[] arr;  // must use delete[], not delete

    // Prefer std::vector
    std::vector<int> vec = {1, 2, 3, 4, 5};
    std::cout << "Prefer std::vector, size: " << vec.size() << '\n';
}

static void demonstrateMemoryLeak() {
    std::cout << "\n--- Memory Leak (Anti-pattern) ---\n";

    // LEAK: memory never freed
    // int* leak = new int{100};

    // FIX: use smart pointer
    auto safe = std::make_unique<int>(100);
    std::cout << "Smart pointer auto-deletes: " << *safe << '\n';
    std::cout << "Memory freed when safe goes out of scope\n";
}

static void demonstrateDoubleDelete() {
    std::cout << "\n--- Double Delete (Undefined Behavior) ---\n";

    int* p = new int{42};
    delete p;
    // delete p;  // UNDEFINED BEHAVIOR: double delete
    p = nullptr;
    std::cout << "Set pointer to nullptr after delete to prevent double delete\n";
}

static void demonstrateNewNothrow() {
    std::cout << "\n--- new (nothrow) ---\n";

    int* p = new (std::nothrow) int{42};
    if (p) {
        std::cout << "Allocated with nothrow: " << *p << '\n';
        delete p;
    } else {
        std::cout << "Allocation failed (returns nullptr instead of throwing)\n";
    }
}

static void demonstratePreferAlternatives() {
    std::cout << "\n--- Prefer Modern Alternatives ---\n";
    std::cout << "new/delete     -> std::make_unique, std::make_shared\n";
    std::cout << "new[]/delete[] -> std::vector, std::array\n";
    std::cout << "malloc/free    -> avoid in C++ (use new or containers)\n";
}

int main() {
    std::cout << "=== Dynamic Memory ===\n\n";
    demonstrateSingleObject();
    demonstrateArrayAllocation();
    demonstrateMemoryLeak();
    demonstrateDoubleDelete();
    demonstrateNewNothrow();
    demonstratePreferAlternatives();
    return 0;
}
