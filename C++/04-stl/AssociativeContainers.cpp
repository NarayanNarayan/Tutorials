/**
 * Demonstrates Associative Containers in C++
 *
 * Topics:
 * - std::map, std::set, multimap, multiset
 * - std::unordered_map, std::unordered_set
 * - std::flat_map, std::flat_set (C++23)
 */

#include <iostream>
#include <map>
#include <set>
#include <string>
#include <unordered_map>
#include <unordered_set>

#if __has_include(<flat_map>) && __has_include(<flat_set>)
#include <flat_map>
#include <flat_set>
#define HAS_FLAT_CONTAINERS 1
#else
#define HAS_FLAT_CONTAINERS 0
#endif

static void demonstrateMap() {
    std::cout << "--- std::map ---\n";

    std::map<std::string, int> scores;
    scores["Alice"] = 95;
    scores["Bob"] = 87;
    scores.emplace("Charlie", 92);

    for (const auto& [name, score] : scores) {
        std::cout << "  " << name << ": " << score << '\n';
    }

    if (scores.contains("Alice")) {  // C++20
        std::cout << "Alice found: " << scores.at("Alice") << '\n';
    }
}

static void demonstrateSet() {
    std::cout << "\n--- std::set ---\n";

    std::set<int> unique = {5, 2, 8, 2, 1, 5};
    std::cout << "Unique sorted: ";
    for (int v : unique) std::cout << v << ' ';
    std::cout << '\n';

    auto [it, inserted] = unique.insert(3);
    std::cout << "Insert 3: " << (inserted ? "new" : "duplicate") << '\n';
}

static void demonstrateUnordered() {
    std::cout << "\n--- Unordered Containers ---\n";

    std::unordered_map<std::string, int> wordCount;
    for (const auto& word : {"the", "cat", "sat", "on", "the", "mat"}) {
        ++wordCount[word];
    }

    for (const auto& [word, count] : wordCount) {
        std::cout << "  " << word << ": " << count << '\n';
    }
}

static void demonstrateFlatContainers() {
    std::cout << "\n--- flat_map / flat_set (C++23) ---\n";

#if HAS_FLAT_CONTAINERS
    std::flat_map<std::string, int> flatScores = {
        {"Alice", 95}, {"Bob", 87}, {"Charlie", 92}
    };

    std::flat_set<int> flatNums = {5, 2, 8, 1, 3};

    std::cout << "flat_map (sorted, contiguous storage):\n";
    for (const auto& [name, score] : flatScores) {
        std::cout << "  " << name << ": " << score << '\n';
    }

    std::cout << "flat_set: ";
    for (int v : flatNums) std::cout << v << ' ';
    std::cout << '\n';
#else
    std::cout << "flat_map/flat_set not available on this standard library\n";
    std::cout << "Use std::map/std::set or upgrade to a C++23 library with flat containers\n";
#endif
    std::cout << "Better cache locality than node-based map/set when available\n";
}

int main() {
    std::cout << "=== Associative Containers ===\n\n";
    demonstrateMap();
    demonstrateSet();
    demonstrateUnordered();
    demonstrateFlatContainers();
    return 0;
}
