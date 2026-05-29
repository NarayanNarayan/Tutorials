/**
 * Demonstrates SFINAE and Type Traits
 */

#include <iostream>
#include <type_traits>
#include <vector>

// SFINAE with enable_if (legacy approach)
template<typename T>
typename std::enable_if<std::is_integral_v<T>, T>::type
safeDivide(T a, T b) {
    return (b != 0) ? a / b : 0;
}

template<typename T>
typename std::enable_if<std::is_floating_point_v<T>, T>::type
safeDivide(T a, T b) {
    return (b != 0.0) ? a / b : 0.0;
}

// Modern: constrained with concepts (preferred)
template<typename T>
requires std::is_arithmetic_v<T>
T safeDivideModern(T a, T b) {
    return (b != T{0}) ? a / b : T{0};
}

template<typename T>
void analyzeType() {
    std::cout << "  is_integral: " << std::is_integral_v<T> << '\n';
    std::cout << "  is_pointer: " << std::is_pointer_v<T> << '\n';
    std::cout << "  is_const: " << std::is_const_v<T> << '\n';
    std::cout << "  is_reference: " << std::is_reference_v<T> << '\n';
}

template<typename T>
using RemoveCVRef = std::remove_cvref_t<T>;

template<typename T>
void decayExample(T&& param) {
    using Decayed = std::decay_t<T>;
    std::cout << "  Original: " << typeid(T).name() << '\n';
    std::cout << "  Decayed: " << typeid(Decayed).name() << '\n';
}

static void demonstrateEnableIf() {
    std::cout << "--- SFINAE with enable_if ---\n";
    std::cout << "safeDivide(10, 3): " << safeDivide(10, 3) << '\n';
    std::cout << "safeDivide(10.0, 3.0): " << safeDivide(10.0, 3.0) << '\n';
}

static void demonstrateTypeTraits() {
    std::cout << "\n--- Type Traits ---\n";
    std::cout << "int:\n";
    analyzeType<int>();
    std::cout << "const int&:\n";
    analyzeType<const int&>();
}

static void demonstrateRemoveAndDecay() {
    std::cout << "\n--- remove_cvref / decay ---\n";
    decayExample(42);
    decayExample(std::vector<int>{1, 2, 3});
}

static void demonstrateWhenToUse() {
    std::cout << "\n--- When to Use What ---\n";
    std::cout << "Concepts:     new code, readable constraints\n";
    std::cout << "if constexpr: branch inside templates\n";
    std::cout << "SFINAE:       legacy libraries, subtle overload resolution\n";
    std::cout << "type_traits:  metaprogramming, conditional compilation\n";
}

int main() {
    std::cout << "=== SFINAE and Type Traits ===\n\n";
    demonstrateEnableIf();
    demonstrateTypeTraits();
    demonstrateRemoveAndDecay();
    demonstrateWhenToUse();
    return 0;
}
