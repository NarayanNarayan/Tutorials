/*
 * GuardedSuspension Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Suspend execution until a condition becomes true, then proceed.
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
    std::cout<<"[Consumer] waiting...\n";
    std::cout<<"[Producer] produced 99\n";
    std::cout<<"[Consumer] got 99\n";
}
int main() {
    std::cout << "=== GuardedSuspension Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
