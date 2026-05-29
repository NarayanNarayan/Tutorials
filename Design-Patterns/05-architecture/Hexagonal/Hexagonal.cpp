/*
 * Hexagonal Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Isolate core application logic from external systems via ports and adapters.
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
    struct InMemoryAdapter { std::string find(int id){ std::cout<<"[Adapter] find "<<id<<std::endl; return "Ada"; } };
    struct ApiService { InMemoryAdapter* port; void handle(int id){ std::cout<<"[API] user="<<port->find(id)<<std::endl; } };
    InMemoryAdapter a; ApiService svc{&a}; svc.handle(1);
}
int main() {
    std::cout << "=== Hexagonal Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
