/*
 * BFF Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Backend for Frontend — tailor API per client type (web, mobile, IoT).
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
    std::cout<<"[BFF] mobile dashboard {userName:Ada, orderCount:1, topOrder:50}\n";
}
int main() {
    std::cout << "=== BFF Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
