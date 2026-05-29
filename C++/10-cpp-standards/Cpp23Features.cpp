/**
 * C++23 Key Features Summary
 */

#include <expected>
#include <format>
#include <iostream>
#include <string>

#if __has_include(<print>)
#include <print>
#define HAS_STD_PRINT 1
#else
#define HAS_STD_PRINT 0
#endif

#if __has_include(<flat_map>)
#include <flat_map>
#define HAS_FLAT_MAP 1
#else
#define HAS_FLAT_MAP 0
#endif

#if __has_include(<generator>)
#include <generator>
#define HAS_GENERATOR 1
#else
#define HAS_GENERATOR 0
#endif

#if HAS_GENERATOR
static std::generator<int> iota(int n) {
    for (int i = 0; i < n; ++i) co_yield i;
}
#endif

static void demonstratePrint() {
    std::cout << "--- std::print / println (C++23) ---\n";
#if HAS_STD_PRINT
    std::print("Hello, {}!\n", "C++23");
    std::println("Value: {}, Pi: {:.2f}", 42, 3.14159);
#else
    std::cout << std::format("Hello, {}!\n", "C++23");
    std::cout << "(std::print not available, using format)\n";
#endif
}

static void demonstrateExpected() {
    std::cout << "\n--- std::expected (C++23) ---\n";

    auto divide = [](int a, int b) -> std::expected<int, std::string> {
        if (b == 0) return std::unexpected(std::string{"Division by zero"});
        return a / b;
    };

    if (auto result = divide(10, 2)) {
        std::cout << "10 / 2 = " << *result << '\n';
    }
    if (auto result = divide(10, 0)) {
        std::cout << "Result: " << *result << '\n';
    } else {
        std::cout << "Error: " << result.error() << '\n';
    }
}

static void demonstrateFlatMap() {
    std::cout << "\n--- flat_map / flat_set (C++23) ---\n";
#if HAS_FLAT_MAP
    std::flat_map<std::string, int> scores = {
        {"Alice", 95}, {"Bob", 87}, {"Charlie", 92}
    };

    for (const auto& [name, score] : scores) {
        std::cout << "  " << name << ": " << score << '\n';
    }
    std::cout << "Contiguous sorted storage, better cache locality\n";
#else
    std::cout << "flat_map not available on this standard library\n";
#endif
}

static void demonstrateGenerator() {
    std::cout << "\n--- std::generator (C++23) ---\n";
#if HAS_GENERATOR
    std::cout << "iota(5): ";
    for (int v : iota(5)) std::cout << v << ' ';
    std::cout << '\n';
#else
    std::cout << "std::generator not available on this compiler\n";
#endif
}

static void demonstrateDeducingThis() {
    std::cout << "\n--- Deducing This (C++23) ---\n";
    std::cout << "Explicit object parameter for unified const/non-const overloads\n";
    std::cout << "struct Widget { void process(this auto&& self) { ... } };\n";
}

static void demonstrateOther() {
    std::cout << "\n--- Other C++23 Features ---\n";
    std::cout << "std::mdspan — multidimensional array view\n";
    std::cout << "Multidimensional subscript operator[]\n";
    std::cout << "if consteval — compile-time branch\n";
    std::cout << "std::move_only_function — move-only callable wrapper\n";
    std::cout << "std::stacktrace — stack trace capture\n";
    std::cout << "std::byteswap, std::unreachable\n";
    std::cout << "ranges::to — materialize range into container\n";
    std::cout << "import std — standard library as module\n";
    std::cout << "size_t literal suffix (uz, z)\n";
}

int main() {
    std::cout << "=== C++23 Features ===\n\n";
    demonstratePrint();
    demonstrateExpected();
    demonstrateFlatMap();
    demonstrateGenerator();
    demonstrateDeducingThis();
    demonstrateOther();
    return 0;
}
