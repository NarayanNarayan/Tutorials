/**
 * Demonstrates Mutexes and Locks in C++
 */

#include <iostream>
#include <mutex>
#include <shared_mutex>
#include <thread>
#include <vector>

static void demonstrateMutex() {
    std::cout << "--- std::mutex ---\n";

    int counter = 0;
    std::mutex mtx;

    auto increment = [&]() {
        for (int i = 0; i < 10000; ++i) {
            std::lock_guard lock(mtx);
            ++counter;
        }
    };

    std::thread t1(increment);
    std::thread t2(increment);
    t1.join();
    t2.join();

    std::cout << "Counter (with mutex): " << counter << '\n';
}

static void demonstrateLockGuard() {
    std::cout << "\n--- lock_guard ---\n";

    std::mutex mtx;
    {
        std::lock_guard lock(mtx);
        std::cout << "  Critical section protected by lock_guard\n";
    }  // automatically unlocks
    std::cout << "  Lock released\n";
}

static void demonstrateUniqueLock() {
    std::cout << "\n--- unique_lock ---\n";

    std::mutex mtx;
    std::unique_lock lock(mtx);
    std::cout << "  unique_lock: defer, try, timed locking supported\n";
    lock.unlock();
    std::cout << "  Manually unlocked\n";
}

static void demonstrateScopedLock() {
    std::cout << "\n--- scoped_lock (C++17) ---\n";

    std::mutex mtx1, mtx2;
    {
        std::scoped_lock lock(mtx1, mtx2);  // deadlock-free multi-lock
        std::cout << "  Both mutexes locked atomically\n";
    }
    std::cout << "  Both released\n";
}

static void demonstrateSharedMutex() {
    std::cout << "\n--- shared_mutex ---\n";

    int data = 0;
    std::shared_mutex rwMutex;

    auto reader = [&]() {
        std::shared_lock lock(rwMutex);
        std::cout << "  Reader: " << data << '\n';
    };

    auto writer = [&]() {
        std::unique_lock lock(rwMutex);
        ++data;
        std::cout << "  Writer: " << data << '\n';
    };

    std::thread r1(reader);
    std::thread w(writer);
    std::thread r2(reader);
    r1.join();
    w.join();
    r2.join();
}

static void demonstrateRecursiveMutex() {
    std::cout << "\n--- recursive_mutex ---\n";

    std::recursive_mutex rmtx;
    std::lock_guard lock1(rmtx);
    {
        std::lock_guard lock2(rmtx);  // same thread can lock again
        std::cout << "  Recursive lock acquired twice\n";
    }
}

int main() {
    std::cout << "=== Mutexes and Locks ===\n\n";
    demonstrateMutex();
    demonstrateLockGuard();
    demonstrateUniqueLock();
    demonstrateScopedLock();
    demonstrateSharedMutex();
    demonstrateRecursiveMutex();
    return 0;
}
