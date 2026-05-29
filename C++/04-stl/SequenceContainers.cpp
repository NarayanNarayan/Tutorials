/**
 * Demonstrates Sequence Containers in C++
 *
 * Topics:
 * - std::vector, std::array, std::deque, std::list
 * - Capacity, reserve, shrink_to_fit
 * - emplace_back vs push_back
 */

#include <array>
#include <deque>
#include <iostream>
#include <list>
#include <vector>

static void demonstrateVector() {
    std::cout << "--- std::vector ---\n";

    std::vector<int> nums = {1, 2, 3};
    nums.push_back(4);
    nums.emplace_back(5);

    std::cout << "Size: " << nums.size() << ", capacity: " << nums.capacity() << '\n';

    nums.reserve(100);
    std::cout << "After reserve(100), capacity: " << nums.capacity() << '\n';

    for (const auto& n : nums) std::cout << n << ' ';
    std::cout << '\n';
}

static void demonstrateArray() {
    std::cout << "\n--- std::array ---\n";

    std::array<int, 5> arr = {10, 20, 30, 40, 50};
    std::cout << "Size: " << arr.size() << ", arr[2]: " << arr[2] << '\n';
    std::cout << "Front: " << arr.front() << ", back: " << arr.back() << '\n';
}

static void demonstrateDeque() {
    std::cout << "\n--- std::deque ---\n";

    std::deque<int> dq;
    dq.push_front(1);
    dq.push_back(2);
    dq.push_front(0);

    std::cout << "Deque: ";
    for (int v : dq) std::cout << v << ' ';
    std::cout << '\n';
}

static void demonstrateList() {
    std::cout << "\n--- std::list ---\n";

    std::list<int> lst = {3, 1, 4, 1, 5};
    lst.sort();
    lst.unique();

    std::cout << "Sorted unique: ";
    for (int v : lst) std::cout << v << ' ';
    std::cout << '\n';

    auto it = lst.begin();
    std::advance(it, 1);
    lst.insert(it, 2);

    std::cout << "After insert: ";
    for (int v : lst) std::cout << v << ' ';
    std::cout << '\n';
}

static void demonstrateContainerChoice() {
    std::cout << "\n--- Container Selection ---\n";
    std::cout << "vector: default choice, cache-friendly, fast iteration\n";
    std::cout << "array:  fixed size, stack allocated\n";
    std::cout << "deque:  fast push/pop at both ends\n";
    std::cout << "list:   stable iterators, frequent middle insert/erase\n";
}

int main() {
    std::cout << "=== Sequence Containers ===\n\n";
    demonstrateVector();
    demonstrateArray();
    demonstrateDeque();
    demonstrateList();
    demonstrateContainerChoice();
    return 0;
}
