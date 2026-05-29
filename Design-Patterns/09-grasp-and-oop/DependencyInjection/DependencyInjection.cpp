/*
 * DependencyInjection Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * Supply dependencies from outside rather than creating them inside a class.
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
    auto log=[](const std::string& m){ std::cout<<"[Logger] "<<m<<std::endl; };
    log("placed order 42");
}
int main() {
    std::cout << "=== DependencyInjection Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
