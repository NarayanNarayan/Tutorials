/*
 * Outbox Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Reliably publish events by writing them to an outbox table in the same DB transaction.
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
    std::cout<<"[DB] order 10 + outbox event in same tx\n";
    std::cout<<"[Publisher] sent OrderCreated id=10\n";
}
int main() {
    std::cout << "=== Outbox Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
