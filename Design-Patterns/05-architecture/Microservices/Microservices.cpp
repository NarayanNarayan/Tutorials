/*
 * Microservices Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Structure an application as a collection of loosely coupled, independently deployable services.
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
    auto orders = [](int id){ std::cout<<"[Orders] created "<<id<<std::endl; };
    auto inventory = [](){ std::cout<<"[Inventory] reserved WIDGET\n"; };
    std::cout<<"[HTTP] POST /orders\n"; orders(1);
    std::cout<<"[HTTP] POST /inventory\n"; inventory();
}
int main() {
    std::cout << "=== Microservices Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
