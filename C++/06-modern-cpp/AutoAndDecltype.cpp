/**
 * Demonstrates auto and decltype in C++
 */

#include <iostream>
#include <string>
#include <type_traits>
#include <vector>

static void demonstrateAuto() {
    std::cout << "--- auto Deduction ---\n";

    auto i = 42;
    auto d = 3.14;
    auto s = std::string{"hello"};
    auto v = std::vector{1, 2, 3};

    std::cout << "i: " << i << ", d: " << d << ", s: " << s << '\n';
    std::cout << "v size: " << v.size() << '\n';

    // auto with references
    auto& ref = i;
    const auto& cref = d;
    ref = 100;
    std::cout << "After ref=100, i: " << i << ", d via cref: " << cref << '\n';
}

static void demonstrateDecltype() {
    std::cout << "\n--- decltype ---\n";

    int x = 42;
    decltype(x) y = 10;
    decltype((x)) z = x;  // double parens -> int&

    std::cout << "y: " << y << ", z: " << z << '\n';

    // decltype(auto) preserves references
    const int& cr = x;
    decltype(auto) da = cr;  // const int&
    std::cout << "decltype(auto) preserves const int&\n";
}

static void demonstrateAutoReturn() {
    std::cout << "\n--- Return Type Deduction ---\n";

    auto multiply = [](auto a, auto b) { return a * b; };
    std::cout << "multiply(3, 4): " << multiply(3, 4) << '\n';
    std::cout << "multiply(2.5, 4): " << multiply(2.5, 4) << '\n';
}

static void demonstrateTrailingReturn() {
    std::cout << "\n--- Trailing Return Type ---\n";

    auto divide = [](auto a, auto b) -> decltype(a / b) {
        return (b != 0) ? a / b : decltype(a / b){0};
    };

    std::cout << "divide(10, 3): " << divide(10, 3) << '\n';
    std::cout << "divide(10.0, 3.0): " << divide(10.0, 3.0) << '\n';
}

int main() {
    std::cout << "=== auto and decltype ===\n\n";
    demonstrateAuto();
    demonstrateDecltype();
    demonstrateAutoReturn();
    demonstrateTrailingReturn();
    return 0;
}
