/*
 * FuturePromise Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Represent a result that will be available asynchronously.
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
    std::promise<std::string> p;
    auto f=p.get_future();
    std::thread([&]{ std::cout<<"[Async] computed\n"; p.set_value("data"); }).detach();
    std::cout<<"[Promise] resolved: "<<f.get()<<std::endl;
}
int main() {
    std::cout << "=== FuturePromise Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
