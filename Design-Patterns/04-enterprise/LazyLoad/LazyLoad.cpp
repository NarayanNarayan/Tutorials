/*
 * LazyLoad Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Delay loading of associated data until it is actually accessed.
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
    struct OrderLinesProxy { int oid; std::vector<std::string> lines; bool loaded=false;
        std::vector<std::string> get(){
            if(!loaded){ lines={"item-A","item-B"}; loaded=true; std::cout<<"[LazyLoad] loaded order "<<oid<<"\n"; }
            return lines;
        }
    };
    OrderLinesProxy p{42}; std::cout<<"[LazyLoad] proxy created\n";
    std::cout<<"Count: "<<p.get().size()<<std::endl;
}
int main() {
    std::cout << "=== LazyLoad Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
