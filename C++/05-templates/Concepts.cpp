/**
 * Demonstrates Concepts in C++20/23
 */

#include <algorithm>
#include <concepts>
#include <iostream>
#include <string>
#include <vector>

template<typename T>
concept Integral = std::is_integral_v<T>;

template<typename T>
concept Addable = requires(T a, T b) {
    { a + b } -> std::convertible_to<T>;
};

template<typename T>
concept Printable = requires(T t) {
    { std::cout << t } -> std::same_as<std::ostream&>;
};

template<Integral T>
T doubleValue(T value) { return value * 2; }

template<Addable T>
T add(T a, T b) { return a + b; }

template<typename Container>
concept HasSize = requires(Container c) {
    { c.size() } -> std::convertible_to<std::size_t>;
};

template<HasSize C>
void printSize(const C& container) {
    std::cout << "  Size: " << container.size() << '\n';
}

template<typename T>
concept Sortable = requires(T& t) {
    requires std::sortable<typename T::iterator>;
    { t.begin() } -> std::same_as<typename T::iterator>;
    { t.end() } -> std::same_as<typename T::iterator>;
};

static void demonstrateBasicConcepts() {
    std::cout << "--- Basic Concepts ---\n";
    std::cout << "doubleValue(21): " << doubleValue(21) << '\n';
    std::cout << "add(3.5, 2.5): " << add(3.5, 2.5) << '\n';
    // doubleValue(3.14);  // ERROR: not Integral
}

static void demonstrateRequires() {
    std::cout << "\n--- requires Expressions ---\n";
    std::vector<int> v = {1, 2, 3};
    printSize(v);
    printSize(std::string{"hello"});
}

static void demonstrateConceptOverloading() {
    std::cout << "\n--- Constrained Overloading ---\n";

    auto describe = []<Integral T>(T value) {
        std::cout << "  Integral: " << value << '\n';
    };

    auto describeFloat = []<std::floating_point T>(T value) {
        std::cout << "  Float: " << value << '\n';
    };

    describe(42);
    describeFloat(3.14);
}

static void demonstrateConceptsVsSFINAE() {
    std::cout << "\n--- Concepts vs SFINAE ---\n";
    std::cout << "Concepts: clearer errors, readable constraints, overload on constraints\n";
    std::cout << "Prefer concepts for new code\n";
}

int main() {
    std::cout << "=== Concepts ===\n\n";
    demonstrateBasicConcepts();
    demonstrateRequires();
    demonstrateConceptOverloading();
    demonstrateConceptsVsSFINAE();
    return 0;
}
