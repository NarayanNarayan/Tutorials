/**
 * Demonstrates Function Templates in C++
 */

#include <iostream>
#include <string>
#include <type_traits>
#include <utility>

template<typename T>
T maximum(T a, T b) {
    return (a > b) ? a : b;
}

template<typename T>
void swapValues(T& a, T& b) {
    T temp = std::move(a);
    a = std::move(b);
    b = std::move(temp);
}

// C++17: auto return type deduction
template<typename T, typename U>
auto add(T a, U b) -> decltype(a + b) {
    return a + b;
}

// Non-type template parameter
template<typename T, std::size_t N>
constexpr std::size_t arraySize(const T (&)[N]) {
    return N;
}

static void demonstrateBasicTemplates() {
    std::cout << "--- Function Templates ---\n";
    std::cout << "max(3, 7): " << maximum(3, 7) << '\n';
    std::cout << "max(3.5, 2.1): " << maximum(3.5, 2.1) << '\n';
    std::cout << "max(\"abc\", \"xyz\"): " << maximum(std::string{"abc"}, std::string{"xyz"}) << '\n';
}

static void demonstrateSwap() {
    std::cout << "\n--- Template Swap ---\n";
    int a = 1, b = 2;
    swapValues(a, b);
    std::cout << "a=" << a << ", b=" << b << '\n';
}

static void demonstrateAutoDeduction() {
    std::cout << "\n--- Mixed Type Addition ---\n";
    std::cout << "add(3, 4.5): " << add(3, 4.5) << '\n';
}

static void demonstrateNonTypeParam() {
    std::cout << "\n--- Non-Type Template Parameter ---\n";
    int arr[] = {1, 2, 3, 4, 5};
    std::cout << "arraySize: " << arraySize(arr) << '\n';
}

int main() {
    std::cout << "=== Function Templates ===\n\n";
    demonstrateBasicTemplates();
    demonstrateSwap();
    demonstrateAutoDeduction();
    demonstrateNonTypeParam();
    return 0;
}
