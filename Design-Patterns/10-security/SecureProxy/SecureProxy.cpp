/*
 * SecureProxy Pattern (10-security)
 * Theme: Auth, claims, and secrets
 * Control access to sensitive operations through an authorization-checking proxy.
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
    auto read=[](const std::string& token){
        if(token!="valid"){ std::cout<<"[SecureProxy] denied\n"; return std::string(); }
        std::cout<<"[SecureProxy] authorized\n"; return std::string("secret-content");
    };
    std::cout<<read("bad")<<std::endl; std::cout<<read("valid")<<std::endl;
}
int main() {
    std::cout << "=== SecureProxy Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
