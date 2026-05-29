/*
 * GRASP Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * General Responsibility Assignment Software Patterns — guidelines for assigning OOP responsibilities.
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
    std::cout<<"[Controller] checkout total=$25.00\n";
}
int main() {
    std::cout << "=== GRASP Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
