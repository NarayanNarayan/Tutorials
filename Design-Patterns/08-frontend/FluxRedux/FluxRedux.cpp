/*
 * FluxRedux Pattern (08-frontend)
 * Theme: UI state and data flow
 * Unidirectional data flow: actions → reducer → new state → view.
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
    int count=0;
    auto dispatch=[&](const std::string& a){ if(a=="INC") count++; std::cout<<"[Store] "<<a<<" -> count="<<count<<std::endl; };
    dispatch("INC"); dispatch("INC");
}
int main() {
    std::cout << "=== FluxRedux Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
