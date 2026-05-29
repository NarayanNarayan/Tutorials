/**
 * C++11 Key Features Summary
 */

#include <initializer_list>
#include <iostream>
#include <memory>
#include <thread>
#include <type_traits>
#include <utility>
#include <vector>

static void demonstrateAutoAndDecltype() {
    std::cout << "--- auto / decltype (C++11) ---\n";
    auto x = 42;
    decltype(x) y = 10;
    std::cout << "x=" << x << ", y=" << y << '\n';
}

static void demonstrateRangeFor() {
    std::cout << "\n--- Range-for (C++11) ---\n";
    std::vector<int> v = {1, 2, 3, 4, 5};
    for (int n : v) std::cout << n << ' ';
    std::cout << '\n';
}

static void demonstrateLambda() {
    std::cout << "\n--- Lambda Expressions (C++11) ---\n";
    auto square = [](int n) { return n * n; };
    std::cout << "square(5): " << square(5) << '\n';
}

static void demonstrateSmartPointers() {
    std::cout << "\n--- Smart Pointers (C++11) ---\n";
    auto ptr = std::make_unique<int>(42);
    auto shared = std::make_shared<std::string>("hello");
    std::cout << "*ptr=" << *ptr << ", shared=" << *shared << '\n';
}

static void demonstrateMoveSemantics() {
    std::cout << "\n--- Move Semantics (C++11) ---\n";
    std::vector<int> a = {1, 2, 3};
    std::vector<int> b = std::move(a);
    std::cout << "Moved, b.size=" << b.size() << ", a.size=" << a.size() << '\n';
}

static void demonstrateNullptr() {
    std::cout << "\n--- nullptr (C++11) ---\n";
    int* p = nullptr;
    std::cout << "p is null: " << (p == nullptr) << '\n';
}

static void demonstrateEnumClass() {
    std::cout << "\n--- enum class (C++11) ---\n";
    enum class Color { Red, Green, Blue };
    Color c = Color::Red;
    std::cout << "enum class is strongly typed and scoped\n";
    (void)c;
}

static void demonstrateInitializerList() {
    std::cout << "\n--- Initializer Lists (C++11) ---\n";
    std::vector<int> v{1, 2, 3, 4, 5};
    std::cout << "Uniform initialization: size=" << v.size() << '\n';
}

static void demonstrateThread() {
    std::cout << "\n--- std::thread (C++11) ---\n";
    std::thread t([]() { std::cout << "  Thread running\n"; });
    t.join();
}

static void demonstrateOther() {
    std::cout << "\n--- Other C++11 Features ---\n";
    std::cout << "constexpr, static_assert, override/final\n";
    std::cout << "std::tuple, std::function, std::bind\n";
    std::cout << "rvalue references, perfect forwarding\n";
    std::cout << "variadic templates, trailing return types\n";
}

int main() {
    std::cout << "=== C++11 Features ===\n\n";
    demonstrateAutoAndDecltype();
    demonstrateRangeFor();
    demonstrateLambda();
    demonstrateSmartPointers();
    demonstrateMoveSemantics();
    demonstrateNullptr();
    demonstrateEnumClass();
    demonstrateInitializerList();
    demonstrateThread();
    demonstrateOther();
    return 0;
}
