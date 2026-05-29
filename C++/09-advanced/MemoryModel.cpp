/**
 * Demonstrates C++ Memory Model
 */

#include <atomic>
#include <iostream>
#include <thread>

static void demonstrateDataRace() {
    std::cout << "--- Data Race (Undefined Behavior) ---\n";
    std::cout << "Concurrent unsynchronized access where at least one is write = data race\n";
    std::cout << "Fix: use std::mutex or std::atomic\n";
}

static void demonstrateHappensBefore() {
    std::cout << "\n--- happens-before Relationship ---\n";

    std::atomic<int> data{0};
    std::atomic<bool> flag{false};

    std::thread producer([&]() {
        data.store(42, std::memory_order_relaxed);
        flag.store(true, std::memory_order_release);  // synchronizes-with
    });

    std::thread consumer([&]() {
        while (!flag.load(std::memory_order_acquire)) {
            std::this_thread::yield();
        }
        int value = data.load(std::memory_order_relaxed);
        std::cout << "  Consumer sees: " << value << " (guaranteed 42)\n";
    });

    producer.join();
    consumer.join();
}

static void demonstrateMemoryOrders() {
    std::cout << "\n--- Memory Order Summary ---\n";

    struct OrderInfo {
        const char* name;
        const char* desc;
    };

    OrderInfo orders[] = {
        {"relaxed",  "No ordering constraints, only atomicity"},
        {"acquire",  "Subsequent reads/writes cannot hoist above"},
        {"release",  "Prior reads/writes cannot sink below"},
        {"acq_rel",  "Both acquire and release"},
        {"seq_cst",  "Total order (default, strongest)"},
    };

    for (const auto& o : orders) {
        std::cout << "  " << o.name << ": " << o.desc << '\n';
    }
}

static void demonstrateFalseSharing() {
    std::cout << "\n--- False Sharing ---\n";
    std::cout << "Two atomics on same cache line cause unnecessary invalidation\n";
    std::cout << "Fix: alignas(64) to separate cache lines\n";
}

int main() {
    std::cout << "=== Memory Model ===\n\n";
    demonstrateDataRace();
    demonstrateHappensBefore();
    demonstrateMemoryOrders();
    demonstrateFalseSharing();
    return 0;
}
