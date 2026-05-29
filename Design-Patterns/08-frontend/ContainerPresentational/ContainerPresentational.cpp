/*
 * ContainerPresentational Pattern (08-frontend)
 * Theme: UI state and data flow
 * Split components into smart (data/logic) and dumb (render-only) parts.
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
    std::cout<<"[Container] fetched users\n";
    std::cout<<"[Presentational] users=[Ada, Lin]\n";
}
int main() {
    std::cout << "=== ContainerPresentational Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
