/**
 * Demonstrates Condition Variables in C++
 */

#include <chrono>
#include <condition_variable>
#include <iostream>
#include <mutex>
#include <queue>
#include <thread>
#include <vector>

static void demonstrateConditionVariable() {
    std::cout << "--- Producer-Consumer ---\n";

    std::queue<int> queue;
    std::mutex mtx;
    std::condition_variable cv;
    bool done = false;

    auto producer = [&]() {
        for (int i = 1; i <= 5; ++i) {
            {
                std::lock_guard lock(mtx);
                queue.push(i);
                std::cout << "  Produced: " << i << '\n';
            }
            cv.notify_one();
            std::this_thread::sleep_for(std::chrono::milliseconds(50));
        }
        {
            std::lock_guard lock(mtx);
            done = true;
        }
        cv.notify_one();
    };

    auto consumer = [&]() {
        while (true) {
            std::unique_lock lock(mtx);
            cv.wait(lock, [&] { return !queue.empty() || done; });

            while (!queue.empty()) {
                int val = queue.front();
                queue.pop();
                std::cout << "  Consumed: " << val << '\n';
            }

            if (done) break;
        }
    };

    std::thread prod(producer);
    std::thread cons(consumer);
    prod.join();
    cons.join();
}

static void demonstrateWaitFor() {
    std::cout << "\n--- wait_for ---\n";

    std::mutex mtx;
    std::condition_variable cv;
    bool ready = false;

    std::unique_lock lock(mtx);
    auto status = cv.wait_for(lock, std::chrono::milliseconds(100),
                              [&] { return ready; });

    if (!ready) {
        std::cout << "  Timed out waiting for condition\n";
    }
}

static void demonstrateNotifyAll() {
    std::cout << "\n--- notify_all ---\n";
    std::cout << "notify_one(): wake one waiting thread\n";
    std::cout << "notify_all(): wake all waiting threads\n";
    std::cout << "Always check condition in a loop (spurious wakeups)\n";
}

int main() {
    std::cout << "=== Condition Variables ===\n\n";
    demonstrateConditionVariable();
    demonstrateWaitFor();
    demonstrateNotifyAll();
    return 0;
}
