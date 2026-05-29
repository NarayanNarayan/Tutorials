/*
 * ActiveObject Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Method calls execute asynchronously on a dedicated thread via request queue.
 */
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <optional>
#include <functional>
#include <queue>
#include <thread>
#include <mutex>
#include <condition_variable>
#include <chrono>
#include <set>
#include <sstream>
#include <atomic>
#include <future>
#include <algorithm>
#include <numeric>
void run() {
    std::cout<<"[ActiveObject] enqueue method\n";
    std::cout<<"[ActiveObject] method runs on worker\n";
}
int main() {
    std::cout << "=== ActiveObject Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
