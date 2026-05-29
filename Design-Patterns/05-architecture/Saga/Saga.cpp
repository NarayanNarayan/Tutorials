/*
 * Saga Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Manage distributed transactions as a sequence of local transactions with compensations.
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
    auto reserve=[](){ std::cout<<"[Saga] reserve\n"; };
    auto charge=[](){ std::cout<<"[Saga] charge fail\n"; throw std::runtime_error("declined"); };
    auto compensate=[](){ std::cout<<"[Saga] compensate\n"; };
    try{ reserve(); charge(); } catch(...){ compensate(); }
}
int main() {
    std::cout << "=== Saga Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
