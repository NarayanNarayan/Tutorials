/*
 * Reactor Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Demultiplex events synchronously and dispatch to handlers (reactive event loop).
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
    std::cout<<"[Reactor] demux read\n"; std::cout<<"[Handler] socket readable\n";
}
int main() {
    std::cout << "=== Reactor Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
