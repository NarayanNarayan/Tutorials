/*
 * IdentityMap Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Ensure each object loads only once per session by keeping a map of IDs to instances.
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
    struct IdentityMap { std::map<std::string, int> cache;
        int get(const std::string& k, std::function<int()> loader){
            if(!cache.count(k)){ cache[k]=loader(); std::cout<<"[IdentityMap] loaded\n"; }
            else std::cout<<"[IdentityMap] cache hit\n";
            return cache[k];
        }
    };
    IdentityMap im; auto loader=[](){ return 42; };
    int a=im.get("User:1",loader), b=im.get("User:1",loader);
    std::cout<<"Same instance: "<<(a==b)<<std::endl;
}
int main() {
    std::cout << "=== IdentityMap Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
