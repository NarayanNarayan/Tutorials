/*
 * MapReduce Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Process large datasets by map (transform) and reduce (aggregate) phases.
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
    std::vector<std::string> words={"hello","world","hello","map"};
    std::cout<<"[Map] emitted "<<words.size()<<" pairs\n";
    std::map<std::string,int> counts;
    for(auto& w: words) counts[w]++;
    std::cout<<"[Reduce] counts computed\n";
}
int main() {
    std::cout << "=== MapReduce Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
