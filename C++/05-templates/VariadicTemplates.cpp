/**
 * Demonstrates Variadic Templates in C++
 */

#include <iostream>
#include <string>

template<typename... Args>
void print(Args&&... args) {
    ((std::cout << args << ' '), ...);  // C++17 fold expression
    std::cout << '\n';
}

template<typename T>
T sum(T value) { return value; }

template<typename T, typename... Rest>
T sum(T first, Rest... rest) {
    return first + sum(rest...);
}

template<typename... Args>
constexpr std::size_t countArgs(Args&&...) {
    return sizeof...(Args);
}

template<typename T, typename... Args>
T maxOf(T first, Args... rest) {
    if constexpr (sizeof...(rest) == 0) return first;
    else {
        T restMax = maxOf(rest...);
        return (first > restMax) ? first : restMax;
    }
}

static void demonstrateParameterPack() {
    std::cout << "--- Variadic print ---\n";
    print(1, 2.5, "hello", 'c');
    std::cout << "Argument count: " << countArgs(1, 2, 3, 4) << '\n';
}

static void demonstrateRecursiveSum() {
    std::cout << "\n--- Recursive Sum ---\n";
    std::cout << "sum(1,2,3,4,5): " << sum(1, 2, 3, 4, 5) << '\n';
}

static void demonstrateMaxOf() {
    std::cout << "\n--- Variadic Max ---\n";
    std::cout << "maxOf(3,7,2,9,1): " << maxOf(3, 7, 2, 9, 1) << '\n';
}

static void demonstrateFoldExpressions() {
    std::cout << "\n--- Fold Expressions ---\n";
    std::cout << "(cout << args << ' ')...  — unary right fold\n";
    std::cout << "(args + ...)             — binary right fold for sum\n";
}

int main() {
    std::cout << "=== Variadic Templates ===\n\n";
    demonstrateParameterPack();
    demonstrateRecursiveSum();
    demonstrateMaxOf();
    demonstrateFoldExpressions();
    return 0;
}
