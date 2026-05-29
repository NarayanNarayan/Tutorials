/**
 * C++20 Key Features Summary
 */

#include <concepts>
#include <coroutine>
#include <iostream>
#include <ranges>
#include <span>
#include <thread>
#include <vector>

#if __has_include(<jthread>)
#include <jthread>
#include <stop_token>
#define HAS_JTHREAD 1
#else
#define HAS_JTHREAD 0
#endif

template<typename T>
concept Numeric = std::is_arithmetic_v<T>;

template<Numeric T>
T doubleIt(T value) { return value * 2; }

static void demonstrateConcepts() {
    std::cout << "--- Concepts (C++20) ---\n";
    std::cout << "doubleIt(21): " << doubleIt(21) << '\n';
    std::cout << "doubleIt(3.5): " << doubleIt(3.5) << '\n';
}

static void demonstrateRanges() {
    std::cout << "\n--- Ranges (C++20) ---\n";
    auto result = std::views::iota(1, 6)
        | std::views::filter([](int n) { return n % 2 == 0; })
        | std::views::transform([](int n) { return n * n; });

    std::cout << "Even squares: ";
    for (int v : result) std::cout << v << ' ';
    std::cout << '\n';
}

static void demonstrateSpan() {
    std::cout << "\n--- std::span (C++20) ---\n";
    std::vector<int> data = {1, 2, 3, 4, 5};
    std::span<int> view(data);
    std::cout << "span size: " << view.size() << ", first: " << view[0] << '\n';
}

static void demonstrateJthread() {
    std::cout << "\n--- std::jthread (C++20) ---\n";
#if HAS_JTHREAD
    std::jthread t([](std::stop_token st) {
        std::cout << "  jthread running\n";
    });
    std::cout << "  Auto-joins at end of scope\n";
#else
    std::thread t([]() { std::cout << "  std::thread fallback\n"; });
    t.join();
    std::cout << "  jthread not available — used std::thread\n";
#endif
}

static void demonstrateSpaceship() {
    std::cout << "\n--- <=> Spaceship (C++20) ---\n";
    int a = 5, b = 10;
    auto cmp = a <=> b;
    std::cout << "5 <=> 10 is less: " << (cmp < 0) << '\n';
}

static void demonstrateDesignatedInit() {
    std::cout << "\n--- Designated Initializers (C++20) ---\n";
    struct Point { int x; int y; int z; };
    Point p{.x = 1, .y = 2, .z = 3};
    std::cout << "Point: (" << p.x << ", " << p.y << ", " << p.z << ")\n";
}

static void demonstrateOther() {
    std::cout << "\n--- Other C++20 Features ---\n";
    std::cout << "Coroutines (co_await, co_yield, co_return)\n";
    std::cout << "Modules (export module, import)\n";
    std::cout << "consteval, constinit\n";
    std::cout << "std::format, std::source_location\n";
    std::cout << "std::counting_semaphore, std::latch, std::barrier\n";
    std::cout << "Calendar and timezone library\n";
}

int main() {
    std::cout << "=== C++20 Features ===\n\n";
    demonstrateConcepts();
    demonstrateRanges();
    demonstrateSpan();
    demonstrateJthread();
    demonstrateSpaceship();
    demonstrateDesignatedInit();
    demonstrateOther();
    return 0;
}
