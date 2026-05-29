/*
 * CircuitBreaker Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Prevent cascading failures by stopping calls to failing dependencies.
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
    std::string state="CLOSED"; int failures=0;
    auto call=[&](bool fail){
        if(state=="OPEN"){ std::cout<<"[CircuitBreaker] OPEN\n"; return; }
        if(fail){ failures++; if(failures>=2){ state="OPEN"; std::cout<<"[CircuitBreaker] OPEN\n"; } }
        else std::cout<<"[CircuitBreaker] success\n";
    };
    call(true); call(true); call(false);
}
int main() {
    std::cout << "=== CircuitBreaker Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
