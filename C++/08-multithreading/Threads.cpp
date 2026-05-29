/**
 * Demonstrates Threads in C++
 */

#include <iostream>
#include <thread>
#include <vector>

#if __has_include(<jthread>)
#include <jthread>
#include <stop_token>
#define HAS_JTHREAD 1
#else
#define HAS_JTHREAD 0
#endif

static void workerFunction(int id) {
    std::cout << "  Worker " << id << " running on thread "
              << std::this_thread::get_id() << '\n';
}

static void demonstrateBasicThread() {
    std::cout << "--- std::thread ---\n";

    std::thread t(workerFunction, 1);
    t.join();
    std::cout << "Thread joined\n";
}

static void demonstrateLambdaThread() {
    std::cout << "\n--- Thread with Lambda ---\n";

    int value = 42;
    std::thread t([value]() {
        std::cout << "  Lambda thread, value: " << value << '\n';
    });
    t.join();
}

static void demonstrateMultipleThreads() {
    std::cout << "\n--- Multiple Threads ---\n";

    std::vector<std::thread> threads;
    for (int i = 0; i < 4; ++i) {
        threads.emplace_back(workerFunction, i);
    }
    for (auto& t : threads) t.join();
}

static void demonstrateJthread() {
    std::cout << "\n--- std::jthread (C++20) ---\n";

#if HAS_JTHREAD
    {
        std::jthread jt([](std::stop_token st) {
            std::cout << "  jthread running, stop requested: "
                      << st.stop_requested() << '\n';
        });
        std::cout << "  jthread will auto-join at end of scope\n";
    }
    std::cout << "  jthread joined automatically\n";
#else
    std::cout << "  std::jthread not available — use std::thread with join()\n";
    std::thread t([]() { std::cout << "  Fallback std::thread\n"; });
    t.join();
#endif
}

static void demonstrateThreadId() {
    std::cout << "\n--- Thread ID ---\n";
    std::cout << "Main thread ID: " << std::this_thread::get_id() << '\n';

    std::thread t([]() {
        std::cout << "Child thread ID: " << std::this_thread::get_id() << '\n';
    });
    t.join();
}

static void demonstrateHardwareConcurrency() {
    std::cout << "\n--- Hardware Concurrency ---\n";
    unsigned int cores = std::thread::hardware_concurrency();
    std::cout << "Available cores: " << cores << '\n';
}

int main() {
    std::cout << "=== Threads ===\n\n";
    demonstrateBasicThread();
    demonstrateLambdaThread();
    demonstrateMultipleThreads();
    demonstrateJthread();
    demonstrateThreadId();
    demonstrateHardwareConcurrency();
    return 0;
}
