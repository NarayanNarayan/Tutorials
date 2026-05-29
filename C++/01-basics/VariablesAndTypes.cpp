/**
 * Demonstrates Variables and Types in C++23
 *
 * Topics:
 * - Fundamental types
 * - auto type deduction
 * - const and constexpr
 * - std::string and std::string_view
 * - Type aliases and typedefs
 */

#include <iostream>
#include <string>
#include <string_view>
#include <type_traits>

static void demonstrateFundamentalTypes() {
    std::cout << "--- Fundamental Types ---\n";

    int age = 30;
    double price = 19.99;
    bool active = true;
    char grade = 'A';

    std::cout << "int: " << age << ", double: " << price
              << ", bool: " << std::boolalpha << active
              << ", char: " << grade << '\n';

    // Fixed-width types
    std::int32_t count = 100;
    std::uint64_t bigNumber = 1'000'000'000ULL;  // digit separators (C++14)
    std::cout << "int32_t: " << count << ", uint64_t: " << bigNumber << '\n';
    std::cout << std::noboolalpha;
}

static void demonstrateAuto() {
    std::cout << "\n--- auto Type Deduction ---\n";

    auto x = 42;           // int
    auto y = 3.14;         // double
    auto name = std::string{"Alice"};
    auto& ref = x;         // int&
    const auto& cref = y;  // const double&

    std::cout << "x: " << x << " (" << typeid(x).name() << ")\n";
    std::cout << "y: " << y << ", name: " << name << '\n';
    ref = 100;
    std::cout << "After ref=100, x: " << x << ", cref: " << cref << '\n';
}

// consteval (C++20): must be evaluable at compile time
consteval int compileTimeOnly(int n) { return n * n; }

static void demonstrateConstAndConstexpr() {
    std::cout << "\n--- const and constexpr ---\n";

    const int maxRetries = 3;
    // maxRetries = 5;  // ERROR: cannot modify const

    constexpr int bufferSize = 256;
    constexpr double pi = 3.141592653589793;

    // Compile-time computation
    constexpr int squared = bufferSize * bufferSize;
    std::cout << "bufferSize: " << bufferSize
              << ", squared (compile-time): " << squared << '\n';
    std::cout << "pi: " << pi << '\n';

    constexpr int result = compileTimeOnly(10);
    std::cout << "compileTimeOnly(10): " << result << '\n';
}

static void demonstrateStrings() {
    std::cout << "\n--- string and string_view ---\n";

    std::string fullName = "John Doe";
    std::string_view view = fullName;  // non-owning view

    std::cout << "string: " << fullName << ", size: " << fullName.size() << '\n';
    std::cout << "string_view: " << view << ", size: " << view.size() << '\n';

    // string_view is efficient for read-only parameters
    auto printGreeting = [](std::string_view name) {
        std::cout << "Hello, " << name << "!\n";
    };
    printGreeting("Alice");
    printGreeting(fullName);  // implicit conversion

    // Substring without allocation
    std::string_view first = view.substr(0, 4);
    std::cout << "First name view: " << first << '\n';
}

static void demonstrateTypeAliases() {
    std::cout << "\n--- Type Aliases ---\n";

    using UserId = std::uint64_t;
    using ScoreMap = std::string;  // simplified for demo

    UserId userId = 42'001;
    std::cout << "UserId: " << userId << '\n';
    std::cout << "Type aliases improve readability (e.g., using UserId = std::uint64_t)\n";
}

int main() {
    std::cout << "=== Variables and Types (C++23) ===\n\n";
    demonstrateFundamentalTypes();
    demonstrateAuto();
    demonstrateConstAndConstexpr();
    demonstrateStrings();
    demonstrateTypeAliases();
    return 0;
}
