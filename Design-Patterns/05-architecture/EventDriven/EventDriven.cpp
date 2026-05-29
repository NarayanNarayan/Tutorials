/*
 * EventDriven Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Components communicate by producing and consuming events asynchronously.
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
    using Handler = std::function<void()>;
    std::map<std::string, std::vector<Handler>> handlers;
    auto publish = [&](const std::string& t){
        std::cout<<"[Bus] publish "<<t<<std::endl;
        for(auto& h: handlers[t]) h();
    };
    handlers["order.placed"].push_back([]{ std::cout<<"[Billing] charge\n"; });
    handlers["order.placed"].push_back([]{ std::cout<<"[Email] notify\n"; });
    publish("order.placed");
}
int main() {
    std::cout << "=== EventDriven Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
