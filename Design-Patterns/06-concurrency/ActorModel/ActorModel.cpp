/*
 * ActorModel Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Encapsulate state behind actors that communicate only via asynchronous messages.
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
    std::queue<std::string> mailbox;
    mailbox.push("increment"); mailbox.push("get");
    std::cout<<"[Counter] received "<<mailbox.front()<<std::endl; mailbox.pop();
    std::cout<<"[Counter] received "<<mailbox.front()<<std::endl;
}
int main() {
    std::cout << "=== ActorModel Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
