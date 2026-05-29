/**
 * Demonstrates async, future, and promise in C++
 */

#include <chrono>
#include <future>
#include <iostream>
#include <thread>
#include <vector>

static int compute(int n) {
    int sum = 0;
    for (int i = 1; i <= n; ++i) sum += i;
    return sum;
}

static void demonstrateAsync() {
    std::cout << "--- std::async ---\n";

    auto future = std::async(std::launch::async, compute, 100);
    std::cout << "Computing in background...\n";
    std::cout << "Result: " << future.get() << '\n';
}

static void demonstratePromiseFuture() {
    std::cout << "\n--- promise / future ---\n";

    std::promise<int> prom;
    std::future<int> fut = prom.get_future();

    std::thread worker([&prom]() {
        std::this_thread::sleep_for(std::chrono::milliseconds(100));
        prom.set_value(42);
    });

    std::cout << "Waiting for promise...\n";
    std::cout << "Value: " << fut.get() << '\n';
    worker.join();
}

static void demonstratePackagedTask() {
    std::cout << "\n--- packaged_task ---\n";

    std::packaged_task<int(int)> task(compute);
    std::future<int> result = task.get_future();

    std::thread t(std::move(task), 50);
    std::cout << "packaged_task result: " << result.get() << '\n';
    t.join();
}

static void demonstrateSharedFuture() {
    std::cout << "\n--- shared_future ---\n";

    std::promise<std::string> prom;
    std::shared_future<std::string> shared = prom.get_future().share();

    std::thread t1([shared]() {
        std::cout << "  Thread 1: " << shared.get() << '\n';
    });
    std::thread t2([shared]() {
        std::cout << "  Thread 2: " << shared.get() << '\n';
    });

    prom.set_value("Hello from shared_future");
    t1.join();
    t2.join();
}

static void demonstrateLaunchPolicy() {
    std::cout << "\n--- Launch Policies ---\n";
    std::cout << "std::launch::async:     run in new thread\n";
    std::cout << "std::launch::deferred:  run on get()/wait()\n";
    std::cout << "default:                implementation chooses\n";
}

int main() {
    std::cout << "=== Async and Future ===\n\n";
    demonstrateAsync();
    demonstratePromiseFuture();
    demonstratePackagedTask();
    demonstrateSharedFuture();
    demonstrateLaunchPolicy();
    return 0;
}
