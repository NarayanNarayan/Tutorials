/*
 * IdempotentConsumer Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Process the same message multiple times without duplicate side effects.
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
    std::set<std::string> seen;
    auto handle=[&](const std::string& id){
        if(seen.count(id)){ std::cout<<"[Consumer] duplicate\n"; return; }
        seen.insert(id); std::cout<<"[Consumer] processed "<<id<<std::endl;
    };
    handle("m-1"); handle("m-1");
}
int main() {
    std::cout << "=== IdempotentConsumer Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
