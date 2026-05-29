/**
 * Demonstrates Atomic Operations in C++
 */

#include <atomic>
#include <iostream>
#include <thread>
#include <vector>

static void demonstrateAtomicCounter() {
    std::cout << "--- Atomic Counter ---\n";

    std::atomic<int> counter{0};

    auto increment = [&]() {
        for (int i = 0; i < 10000; ++i) {
            ++counter;
        }
    };

    std::thread t1(increment);
    std::thread t2(increment);
    t1.join();
    t2.join();

    std::cout << "Counter: " << counter << " (expected 20000)\n";
}

static void demonstrateAtomicOperations() {
    std::cout << "\n--- Atomic Operations ---\n";

    std::atomic<int> value{10};

    std::cout << "load(): " << value.load() << '\n';
    value.store(20);
    std::cout << "After store(20): " << value.load() << '\n';

    int old = value.exchange(30);
    std::cout << "exchange(30), old: " << old << ", new: " << value.load() << '\n';

    bool success = value.compare_exchange_strong(old, 40);
    std::cout << "CAS success: " << success << ", value: " << value.load() << '\n';
}

static void demonstrateMemoryOrder() {
    std::cout << "\n--- Memory Ordering ---\n";

    std::cout << "memory_order_relaxed:  no synchronization\n";
    std::cout << "memory_order_acquire:  read synchronizes-with release\n";
    std::cout << "memory_order_release:  write synchronizes-with acquire\n";
    std::cout << "memory_order_seq_cst:  sequential consistency (default)\n";

    std::atomic<bool> ready{false};
    std::atomic<int> data{0};

    std::thread producer([&]() {
        data.store(42, std::memory_order_relaxed);
        ready.store(true, std::memory_order_release);
    });

    std::thread consumer([&]() {
        while (!ready.load(std::memory_order_acquire)) {
            std::this_thread::yield();
        }
        std::cout << "  Consumer read: " << data.load(std::memory_order_relaxed) << '\n';
    });

    producer.join();
    consumer.join();
}

static void demonstrateAtomicFlag() {
    std::cout << "\n--- atomic_flag ---\n";

    std::atomic_flag lock = ATOMIC_FLAG_INIT;

    auto task = [&]() {
        while (lock.test_and_set(std::memory_order_acquire)) {
            std::this_thread::yield();
        }
        // critical section
        lock.clear(std::memory_order_release);
    };

    std::thread t1(task);
    std::thread t2(task);
    t1.join();
    t2.join();
    std::cout << "  Spin lock completed\n";
}

static void demonstrateFetchAdd() {
    std::cout << "\n--- fetch_add ---\n";

    std::atomic<int> total{0};
    std::vector<std::thread> threads;

    for (int i = 0; i < 4; ++i) {
        threads.emplace_back([&total]() {
            for (int j = 0; j < 1000; ++j) {
                total.fetch_add(1, std::memory_order_relaxed);
            }
        });
    }

    for (auto& t : threads) t.join();
    std::cout << "Total: " << total << " (expected 4000)\n";
}

int main() {
    std::cout << "=== Atomic Operations ===\n\n";
    demonstrateAtomicCounter();
    demonstrateAtomicOperations();
    demonstrateMemoryOrder();
    demonstrateAtomicFlag();
    demonstrateFetchAdd();
    return 0;
}
