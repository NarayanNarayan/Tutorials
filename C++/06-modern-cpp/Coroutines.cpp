/**
 * Demonstrates Coroutines in C++20/23
 *
 * Uses std::generator (C++23) for lazy sequences when available
 */

#include <coroutine>
#include <iostream>

#if __has_include(<generator>)
#include <generator>
#define HAS_GENERATOR 1
#else
#define HAS_GENERATOR 0
#endif

#if HAS_GENERATOR

static std::generator<int> fibonacci(int count) {
    int a = 0, b = 1;
    for (int i = 0; i < count; ++i) {
        co_yield a;
        int next = a + b;
        a = b;
        b = next;
    }
}

static std::generator<int> range(int start, int end, int step = 1) {
    for (int i = start; i < end; i += step) {
        co_yield i;
    }
}

#endif

static void demonstrateGenerator() {
    std::cout << "--- std::generator (C++23) ---\n";

#if HAS_GENERATOR
    std::cout << "Fibonacci(10): ";
    for (int v : fibonacci(10)) std::cout << v << ' ';
    std::cout << '\n';

    std::cout << "range(0,10,2): ";
    for (int v : range(0, 10, 2)) std::cout << v << ' ';
    std::cout << '\n';
#else
    std::cout << "std::generator not available on this standard library\n";
    std::cout << "Requires C++23 library support (__cpp_lib_generator)\n";
#endif
}

static void demonstrateLazyPipeline() {
    std::cout << "\n--- Lazy Pipeline ---\n";

#if HAS_GENERATOR
    std::cout << "Squares 1-10: ";
    for (int v : range(1, 11)) std::cout << (v * v) << ' ';
    std::cout << '\n';
#else
    std::cout << "Squares 1-10: ";
    for (int i = 1; i <= 10; ++i) std::cout << (i * i) << ' ';
    std::cout << '\n';
#endif
}

static void demonstrateCoroutineConcepts() {
    std::cout << "\n--- Coroutine Concepts ---\n";
    std::cout << "co_yield: produce a value and suspend\n";
    std::cout << "co_await:  suspend until awaitable completes\n";
    std::cout << "co_return: finish coroutine\n";
    std::cout << "Use cases: generators, async I/O, state machines\n";
}

struct SimpleAwaitable {
    bool await_ready() const noexcept { return true; }
    void await_suspend(std::coroutine_handle<>) const noexcept {}
    int await_resume() const noexcept { return 42; }
};

#if HAS_GENERATOR
static std::generator<int> simpleCoroutine() {
    co_yield 1;
    co_yield 2;
    int value = co_await SimpleAwaitable{};
    co_yield value;
}
#endif

static void demonstrateCoAwait() {
    std::cout << "\n--- co_await ---\n";
#if HAS_GENERATOR
    std::cout << "simpleCoroutine: ";
    for (int v : simpleCoroutine()) std::cout << v << ' ';
    std::cout << '\n';
#else
    std::cout << "Skipped (generator not available)\n";
#endif
}

int main() {
    std::cout << "=== Coroutines ===\n\n";
    demonstrateGenerator();
    demonstrateLazyPipeline();
    demonstrateCoAwait();
    demonstrateCoroutineConcepts();
    return 0;
}
