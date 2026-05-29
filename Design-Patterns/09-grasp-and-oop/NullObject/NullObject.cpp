/*
 * NullObject Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * Use a no-op object instead of null checks.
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
    auto greet=[](bool nullLog,const std::string& n){
        if(!nullLog) std::cout<<"[Logger] hello\n";
        std::cout<<"[App] greeted "<<n<<std::endl;
    };
    greet(true,"Ada"); greet(false,"Lin");
}
int main() {
    std::cout << "=== NullObject Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
