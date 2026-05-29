/**
 * C++14 Key Features Summary
 */

#include <iostream>
#include <memory>
#include <string>

static void demonstrateGenericLambda() {
    std::cout << "--- Generic Lambdas (C++14) ---\n";
    auto print = [](const auto& value) { std::cout << value << ' '; };
    print(42);
    print(3.14);
    print("hello");
    std::cout << '\n';
}

static void demonstrateAutoReturn() {
    std::cout << "\n--- Auto Return Type (C++14) ---\n";
    auto multiply = [](auto a, auto b) { return a * b; };
    std::cout << "multiply(3, 4): " << multiply(3, 4) << '\n';
    std::cout << "multiply(2.5, 4): " << multiply(2.5, 4) << '\n';
}

static void demonstrateDigitSeparators() {
    std::cout << "\n--- Digit Separators (C++14) ---\n";
    int million = 1'000'000;
    double pi = 3.14'159'265;
    int binary = 0b1010'1100;
    int hex = 0xFF'00'AA;
    std::cout << "million=" << million << ", pi=" << pi << '\n';
    std::cout << "binary=" << binary << ", hex=" << hex << '\n';
}

static void demonstrateMakeUnique() {
    std::cout << "\n--- make_unique (C++14) ---\n";
    auto ptr = std::make_unique<std::string>("Hello C++14");
    std::cout << *ptr << '\n';
}

static void demonstrateBinaryLiterals() {
    std::cout << "\n--- Binary Literals (C++14) ---\n";
    int flags = 0b1111'0000;
    std::cout << "flags: " << flags << '\n';
}

static void demonstrateOther() {
    std::cout << "\n--- Other C++14 Features ---\n";
    std::cout << "std::exchange, std::integer_sequence\n";
    std::cout << "Variable templates (template<typename T> constexpr T pi = ...)\n";
    std::cout << "decltype(auto), generalized lambda capture [x = std::move(y)]\n";
    std::cout << "std::shared_timed_mutex\n";
}

int main() {
    std::cout << "=== C++14 Features ===\n\n";
    demonstrateGenericLambda();
    demonstrateAutoReturn();
    demonstrateDigitSeparators();
    demonstrateMakeUnique();
    demonstrateBinaryLiterals();
    demonstrateOther();
    return 0;
}
