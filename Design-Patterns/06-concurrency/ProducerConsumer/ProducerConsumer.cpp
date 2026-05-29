/*
 * ProducerConsumer Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Decouple data production from consumption via a shared buffer.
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
    std::queue<std::string> q;
    for(int i=0;i<3;i++){ q.push("task-"+std::to_string(i)); std::cout<<"[Producer] task-"<<i<<std::endl; }
    while(!q.empty()){ std::cout<<"[Consumer] "<<q.front()<<std::endl; q.pop(); }
}
int main() {
    std::cout << "=== ProducerConsumer Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
