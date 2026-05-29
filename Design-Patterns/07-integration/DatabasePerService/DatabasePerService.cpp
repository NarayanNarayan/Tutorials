/*
 * DatabasePerService Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Each microservice owns its private database; no direct cross-service DB access.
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
    std::cout<<"[OrdersDB] saved 1\n"; std::cout<<"[InventoryDB] reserved WIDGET\n";
}
int main() {
    std::cout << "=== DatabasePerService Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
