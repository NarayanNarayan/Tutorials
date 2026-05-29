/*
 * Bulkhead Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Isolate resources so failure in one pool does not exhaust all resources.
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
    auto acquire = [](const std::string& name, int& used, int limit){
        if(used>=limit){ std::cout<<"[Bulkhead] "<<name<<" full\n"; return; }
        used++; std::cout<<"[Bulkhead] "<<name<<" acquired\n";
    };
    int c=0; acquire("critical",c,2); acquire("critical",c,2); acquire("critical",c,2);
}
int main() {
    std::cout << "=== Bulkhead Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
