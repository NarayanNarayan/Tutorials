/*
 * ApiGateway Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Single entry point routing client requests to appropriate backend services.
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
    auto route = [](const std::string& path){
        std::string out = path.find("/users")==0?"users-service":path.find("/orders")==0?"orders-service":"404";
        std::cout<<"[Gateway] "<<path<<" -> "<<out<<std::endl;
    };
    route("/users/1"); route("/orders/5");
}
int main() {
    std::cout << "=== ApiGateway Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
