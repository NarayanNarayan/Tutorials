/*
 * CQRS Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Separate read models (queries) from write models (commands).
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
    auto cmd = [](const std::string& c){ std::cout<<"[CommandBus] "<<c<<std::endl; };
    auto qry = [](){ std::cout<<"[QueryBus] GetUser\n"; return std::string("Ada"); };
    cmd("CreateUser"); std::cout<<"Result: "<<qry()<<std::endl;
}
int main() {
    std::cout << "=== CQRS Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
