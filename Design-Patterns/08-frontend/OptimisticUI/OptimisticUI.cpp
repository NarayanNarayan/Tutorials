/*
 * OptimisticUI Pattern (08-frontend)
 * Theme: UI state and data flow
 * Update UI immediately assuming success; rollback on failure.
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
    int likes=10, prev=likes; likes++; std::cout<<"[UI] optimistic likes="<<likes<<std::endl;
    likes=prev; std::cout<<"[UI] rollback likes="<<likes<<std::endl;
}
int main() {
    std::cout << "=== OptimisticUI Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
