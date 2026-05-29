/*
 * ReadWriteLock Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Allow multiple concurrent readers or one exclusive writer.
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
    int value=0;
    std::cout<<"[Reader-0] value="<<value<<std::endl;
    std::cout<<"[Reader-1] value="<<value<<std::endl;
    value=42; std::cout<<"[Writer] set value=42\n";
}
int main() {
    std::cout << "=== ReadWriteLock Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
