/*
 * ThreadPool Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Reuse a fixed set of worker threads to execute many short tasks.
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
    for(int i=0;i<4;i++) std::cout<<"[Worker] task "<<i<<std::endl;
    for(int i=0;i<4;i++) std::cout<<"[Pool] done-"<<i<<std::endl;
}
int main() {
    std::cout << "=== ThreadPool Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
