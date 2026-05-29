/*
 * InversionOfControl Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * Framework controls flow and calls application code via hooks/callbacks.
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
    std::cout<<"[IoC] framework starting\n"; std::cout<<"[Plugin] audit hook\n";
}
int main() {
    std::cout << "=== InversionOfControl Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
